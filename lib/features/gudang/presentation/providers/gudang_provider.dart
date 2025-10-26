import 'package:flutter/foundation.dart';

import '../../data/gudang_model.dart';
import '../../data/gudang_request.dart';
import '../../data/gudang_service.dart';
import '../../data/gudang_stats.dart';

enum GudangManagementState {
  initial,
  loading,
  loaded,
  error,
}

class GudangProvider extends ChangeNotifier {
  final GudangService _gudangService;

  GudangProvider(this._gudangService);

  // State
  GudangManagementState _state = GudangManagementState.initial;
  String? _errorMessage;
  
  // Gudang List
  List<Gudang> _gudangList = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _hasMorePages = false;
  
  // Filters
  String? _searchQuery;
  int? _statusFilter; // 1 = aktif, 0 = tidak aktif, null = semua
  
  // Stats
  GudangStatsData? _gudangStats;
  
  // Loading states for individual operations
  bool _isCreatingGudang = false;
  bool _isUpdatingGudang = false;
  bool _isDeletingGudang = false;
  bool _isTogglingStatus = false;
  Set<int> _loadingGudangIds = {};

  // Getters
  GudangManagementState get state => _state;
  String? get errorMessage => _errorMessage;
  List<Gudang> get gudangList => _gudangList;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  bool get hasMorePages => _hasMorePages;
  String? get searchQuery => _searchQuery;
  int? get statusFilter => _statusFilter;
  GudangStatsData? get gudangStats => _gudangStats;
  bool get isCreatingGudang => _isCreatingGudang;
  bool get isUpdatingGudang => _isUpdatingGudang;
  bool get isDeletingGudang => _isDeletingGudang;
  bool get isTogglingStatus => _isTogglingStatus;
  
  bool isGudangLoading(int gudangId) => _loadingGudangIds.contains(gudangId);
  
  // Pagination info for UI
  Map<String, dynamic>? get paginationInfo {
    if (_total == 0) return null;
    return {
      'currentPage': _currentPage,
      'lastPage': _lastPage,
      'total': _total,
      'hasMorePages': _hasMorePages,
      'hasPreviousPages': _currentPage > 1,
    };
  }

  // Status filter options
  List<Map<String, dynamic>> get statusOptions => [
    {'value': null, 'label': 'Semua Status'},
    {'value': 1, 'label': 'Aktif'},
    {'value': 0, 'label': 'Tidak Aktif'},
  ];

  // Initialize data
  Future<void> initialize() async {
    await Future.wait([
      loadGudang(),
      loadStats(),
    ]);
  }

  // Load gudang with pagination and filters
  Future<void> loadGudang({
    int page = 1,
    bool refresh = false,
  }) async {
    if (page == 1) {
      _setState(GudangManagementState.loading);
      if (refresh) {
        _gudangList.clear();
        _currentPage = 1;
      }
    }

    final result = await _gudangService.getGudang(
      page: page,
      search: _searchQuery,
      status: _statusFilter,
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(GudangManagementState.error);
      },
      (response) {
        if (page == 1) {
          _gudangList = response.data.data;
        } else {
          _gudangList.addAll(response.data.data);
        }
        
        _currentPage = response.data.currentPage;
        _lastPage = response.data.lastPage;
        _total = response.data.total;
        _hasMorePages = _currentPage < _lastPage;
        
        _setState(GudangManagementState.loaded);
      },
    );
  }

  // Load more gudang (pagination)
  Future<void> loadMoreGudang() async {
    if (_hasMorePages && _state != GudangManagementState.loading) {
      await loadGudang(page: _currentPage + 1);
    }
  }

  // Navigate to specific page
  Future<void> goToPage(int page) async {
    if (page >= 1 && page <= _lastPage && page != _currentPage) {
      await loadGudang(page: page, refresh: true);
    }
  }

  // Navigate to next page
  Future<void> nextPage() async {
    if (_hasMorePages) {
      await goToPage(_currentPage + 1);
    }
  }

  // Navigate to previous page  
  Future<void> previousPage() async {
    if (_currentPage > 1) {
      await goToPage(_currentPage - 1);
    }
  }

  // Search gudang
  Future<void> searchGudang(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    await loadGudang(refresh: true);
  }

  // Filter by status
  Future<void> filterByStatus(int? status) async {
    _statusFilter = status;
    await loadGudang(refresh: true);
  }

  // Clear filters
  Future<void> clearFilters() async {
    _searchQuery = null;
    _statusFilter = null;
    await loadGudang(refresh: true);
  }

  // Create gudang
  Future<bool> createGudang(CreateGudangRequest request) async {
    _isCreatingGudang = true;
    notifyListeners();

    final result = await _gudangService.createGudang(request);
    
    _isCreatingGudang = false;
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Refresh the list to include new gudang
        loadGudang(refresh: true);
        return true;
      },
    );
  }

  // Update gudang
  Future<bool> updateGudang(int id, UpdateGudangRequest request) async {
    _isUpdatingGudang = true;
    _loadingGudangIds.add(id);
    notifyListeners();

    final result = await _gudangService.updateGudang(id, request);
    
    _isUpdatingGudang = false;
    _loadingGudangIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Update gudang in the list
        final gudangIndex = _gudangList.indexWhere((gudang) => gudang.id == id);
        if (gudangIndex != -1) {
          _gudangList[gudangIndex] = response.data;
          notifyListeners();
        }
        return true;
      },
    );
  }

  // Delete gudang
  Future<bool> deleteGudang(int id) async {
    _isDeletingGudang = true;
    _loadingGudangIds.add(id);
    notifyListeners();

    final result = await _gudangService.deleteGudang(id);
    
    _isDeletingGudang = false;
    _loadingGudangIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (success) {
        // Remove gudang from the list
        _gudangList.removeWhere((gudang) => gudang.id == id);
        _total = _total - 1;
        notifyListeners();
        return true;
      },
    );
  }

  // Toggle gudang status
  Future<bool> toggleGudangStatus(int id) async {
    _isTogglingStatus = true;
    _loadingGudangIds.add(id);
    notifyListeners();

    final result = await _gudangService.toggleGudangStatus(id);
    
    _isTogglingStatus = false;
    _loadingGudangIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Update gudang in the list
        final gudangIndex = _gudangList.indexWhere((gudang) => gudang.id == id);
        if (gudangIndex != -1) {
          _gudangList[gudangIndex] = response.data;
          notifyListeners();
        }
        return true;
      },
    );
  }

  // Load gudang statistics
  Future<void> loadStats() async {
    final result = await _gudangService.getGudangStats();
    
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (response) {
        _gudangStats = response.data;
        notifyListeners();
      },
    );
  }

  // Get gudang by id
  Gudang? getGudangById(int id) {
    try {
      return _gudangList.firstWhere((gudang) => gudang.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get gudang detail from API
  Future<Gudang?> getGudangDetail(int id) async {
    final result = await _gudangService.getGudangById(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return null;
      },
      (response) {
        return response.data;
      },
    );
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Private methods
  void _setState(GudangManagementState state) {
    _state = state;
    notifyListeners();
  }
}