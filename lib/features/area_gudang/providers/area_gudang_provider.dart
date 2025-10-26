import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/area_gudang_service.dart';

class AreaGudangProvider with ChangeNotifier {
  final AreaGudangService _service;

  AreaGudangProvider(this._service);

  // State variables
  List<AreaGudang> _areaGudangList = [];
  AreaGudangStatsResponse? _stats;
  AreaGudang? _selectedAreaGudang;
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  bool _isToggling = false;
  
  String? _error;
  String? _createError;
  String? _updateError;
  String? _deleteError;

  // Pagination variables
  int _currentPage = 1;
  int _lastPage = 1;
  int _perPage = 10;
  int _total = 0;
  bool _hasMoreData = false;

  // Filter variables
  String _searchQuery = '';
  String? _filterGudangId;
  String? _filterJenisArea;
  bool? _filterTersedia;
  String _sortBy = 'nama_area';
  String _sortOrder = 'asc';

  // Getters
  List<AreaGudang> get areaGudangList => _areaGudangList;
  AreaGudangStatsResponse? get stats => _stats;
  AreaGudang? get selectedAreaGudang => _selectedAreaGudang;
  
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get isToggling => _isToggling;
  
  String? get error => _error;
  String? get createError => _createError;
  String? get updateError => _updateError;
  String? get deleteError => _deleteError;

  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get perPage => _perPage;
  int get total => _total;
  bool get hasMoreData => _hasMoreData;
  bool get hasNextPage => _hasMoreData;

  String get searchQuery => _searchQuery;
  String? get filterGudangId => _filterGudangId;
  String? get filterJenisArea => _filterJenisArea;
  bool? get filterTersedia => _filterTersedia;
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;

  // Get area gudang list with filters and pagination
  Future<void> getAreaGudang({
    int page = 1,
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _currentPage = 1;
      _areaGudangList.clear();
      _error = null;
    }

    if (page == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    try {
      final result = await _service.getAreaGudang(
        page: page,
        perPage: _perPage,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        gudangId: _filterGudangId,
        jenisArea: _filterJenisArea,
        tersedia: _filterTersedia,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      );

      result.fold(
        (failure) {
          _error = failure.message;
        },
        (response) {
          if (isRefresh || page == 1) {
            _areaGudangList = response.data;
          } else {
            _areaGudangList.addAll(response.data);
          }

          _currentPage = response.currentPage;
          _lastPage = response.lastPage;
          _perPage = response.perPage;
          _total = response.total;
          _hasMoreData = response.hasNextPage;
          _error = null;
        },
      );

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Get area gudang stats
  Future<void> getAreaGudangStats({
    String? gudangId,
    String? jenisArea,
  }) async {
    try {
      final result = await _service.getAreaGudangStats(
        gudangId: gudangId,
        jenisArea: jenisArea,
      );
      
      result.fold(
        (failure) {
          // Silently fail for stats - don't block the UI
          print('Exception getting area gudang stats: ${failure.message}');
          _stats = null;
        },
        (stats) {
          _stats = stats;
        },
      );
      
      notifyListeners();
    } catch (e) {
      // Silently fail for stats - don't block the UI
      print('Exception getting area gudang stats: ${e.toString()}');
      _stats = null;
      notifyListeners();
    }
  }

  // Get area gudang by ID
  Future<void> getAreaGudangById(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getAreaGudangById(id);
      
      result.fold(
        (failure) {
          _error = failure.message;
          _selectedAreaGudang = null;
        },
        (areaGudang) {
          _selectedAreaGudang = areaGudang;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
      _selectedAreaGudang = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create area gudang
  Future<bool> createAreaGudang(CreateAreaGudangRequest request) async {
    _isCreating = true;
    _createError = null;
    notifyListeners();

    try {
      final result = await _service.createAreaGudang(request);
      
      return result.fold(
        (failure) {
          _createError = failure.message;
          return false;
        },
        (areaGudang) {
          _areaGudangList.insert(0, areaGudang);
          _createError = null;
          return true;
        },
      );
    } catch (e) {
      _createError = e.toString();
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Update area gudang
  Future<bool> updateAreaGudang(String id, UpdateAreaGudangRequest request) async {
    _isUpdating = true;
    _updateError = null;
    notifyListeners();

    try {
      final result = await _service.updateAreaGudang(id, request);
      
      return result.fold(
        (failure) {
          _updateError = failure.message;
          return false;
        },
        (areaGudang) {
          final index = _areaGudangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _areaGudangList[index] = areaGudang;
          }
          
          if (_selectedAreaGudang?.id.toString() == id) {
            _selectedAreaGudang = areaGudang;
          }
          
          _updateError = null;
          return true;
        },
      );
    } catch (e) {
      _updateError = e.toString();
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Delete area gudang
  Future<bool> deleteAreaGudang(String id) async {
    _isDeleting = true;
    _deleteError = null;
    notifyListeners();

    try {
      final result = await _service.deleteAreaGudang(id);
      
      return result.fold(
        (failure) {
          _deleteError = failure.message;
          return false;
        },
        (success) {
          _areaGudangList.removeWhere((item) => item.id.toString() == id);
          
          if (_selectedAreaGudang?.id.toString() == id) {
            _selectedAreaGudang = null;
          }
          
          _deleteError = null;
          return true;
        },
      );
    } catch (e) {
      _deleteError = e.toString();
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // Toggle area gudang status
  Future<bool> toggleAreaGudangStatus(String id) async {
    _isToggling = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.toggleAreaGudangStatus(id);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (areaGudang) {
          final index = _areaGudangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _areaGudangList[index] = areaGudang;
          }
          
          if (_selectedAreaGudang?.id.toString() == id) {
            _selectedAreaGudang = areaGudang;
          }
          
          _error = null;
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isToggling = false;
      notifyListeners();
    }
  }

  // Toggle status area gudang (alias for toggleAreaGudangStatus)
  Future<bool> toggleStatusAreaGudang(String id) async {
    return await toggleAreaGudangStatus(id);
  }

  // Load more data
  Future<void> loadMoreData() async {
    if (_hasMoreData && !_isLoadingMore) {
      await getAreaGudang(page: _currentPage + 1);
    }
  }

  // Load next page (alias for loadMoreData)
  Future<void> loadNextPage() async {
    await loadMoreData();
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAreaGudang(page: 1, isRefresh: true);
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Clear search (alias for empty search query)
  void clearSearch() {
    setSearchQuery('');
  }

  // Set gudang filter
  void setFilterGudangId(String? gudangId) {
    _filterGudangId = gudangId;
    notifyListeners();
  }

  // Set jenis area filter
  void setFilterJenisArea(String? jenisArea) {
    _filterJenisArea = jenisArea;
    notifyListeners();
  }

  // Set tersedia filter
  void setFilterTersedia(bool? tersedia) {
    _filterTersedia = tersedia;
    notifyListeners();
  }

  // Set sort parameters
  void setSortParameters(String sortBy, String sortOrder) {
    _sortBy = sortBy;
    _sortOrder = sortOrder;
    notifyListeners();
  }

  // Set sorting (alias for setSortParameters)
  void setSorting(String sortBy, String sortOrder) {
    setSortParameters(sortBy, sortOrder);
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _filterGudangId = null;
    _filterJenisArea = null;
    _filterTersedia = null;
    notifyListeners();
  }

  // Clear all filters and search (alias for clearFilters)
  void clearAllFiltersAndSearch() {
    clearFilters();
  }

  // Clear errors
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCreateError() {
    _createError = null;
    notifyListeners();
  }

  void clearUpdateError() {
    _updateError = null;
    notifyListeners();
  }

  void clearDeleteError() {
    _deleteError = null;
    notifyListeners();
  }

  // Clear selected area gudang
  void clearSelectedAreaGudang() {
    _selectedAreaGudang = null;
    notifyListeners();
  }

  // Reset all state
  void reset() {
    _areaGudangList.clear();
    _selectedAreaGudang = null;
    _stats = null;
    _error = null;
    _createError = null;
    _updateError = null;
    _deleteError = null;
    _currentPage = 1;
    _searchQuery = '';
    _filterGudangId = null;
    _filterJenisArea = null;
    _filterTersedia = null;
    _sortBy = 'nama_area';
    _sortOrder = 'asc';
    notifyListeners();
  }
}