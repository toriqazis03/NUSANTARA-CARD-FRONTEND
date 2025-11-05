import 'package:flutter/foundation.dart';

import '../data/log_aktivitas_model.dart';
import '../data/log_aktivitas_service.dart';

class LogAktivitasProvider extends ChangeNotifier {
  final LogAktivitasService _logAktivitasService;

  LogAktivitasProvider(this._logAktivitasService);

  // State variables
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isLoadingDetail = false;
  String? _error;
  LogAktivitasPaginatedResponse? _logAktivitasResponse;
  LogAktivitas? _selectedLogAktivitas;
  LogAktivitasFilter _currentFilter = const LogAktivitasFilter();
  List<String> _aksiTypes = [];
  List<String> _modelTypes = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get error => _error;
  LogAktivitasPaginatedResponse? get logAktivitasResponse => _logAktivitasResponse;
  List<LogAktivitas> get logAktivitasList => _logAktivitasResponse?.data ?? [];
  LogAktivitas? get selectedLogAktivitas => _selectedLogAktivitas;
  LogAktivitasFilter get currentFilter => _currentFilter;
  List<String> get aksiTypes => _aksiTypes;
  List<String> get modelTypes => _modelTypes;
  
  bool get hasNextPage => _logAktivitasResponse?.nextPageUrl != null;
  bool get hasPreviousPage => _logAktivitasResponse?.prevPageUrl != null;
  int get currentPage => _logAktivitasResponse?.currentPage ?? 1;
  int get totalPages => _logAktivitasResponse?.lastPage ?? 1;
  int get totalItems => _logAktivitasResponse?.total ?? 0;

  /// Load log aktivitas with filtering and pagination
  Future<void> loadLogAktivitas({
    LogAktivitasFilter? filter,
    bool loadMore = false,
  }) async {
    if (loadMore) {
      if (_isLoadingMore || !hasNextPage) return;
      _isLoadingMore = true;
      filter = _currentFilter.copyWith(page: currentPage + 1);
    } else {
      _isLoading = true;
      _error = null;
    }

    _currentFilter = filter ?? _currentFilter;
    notifyListeners();

    try {
      final result = await _logAktivitasService.getLogAktivitas(filter: _currentFilter);

      result.fold(
        (failure) {
          _error = failure.message;
          if (loadMore) {
            _isLoadingMore = false;
          } else {
            _isLoading = false;
          }
        },
        (response) {
          if (loadMore && _logAktivitasResponse != null) {
            // Append new data to existing list
            final currentData = List<LogAktivitas>.from(_logAktivitasResponse!.data);
            currentData.addAll(response.data);
            
            _logAktivitasResponse = LogAktivitasPaginatedResponse(
              currentPage: response.currentPage,
              data: currentData,
              firstPageUrl: response.firstPageUrl,
              from: response.from,
              lastPage: response.lastPage,
              lastPageUrl: response.lastPageUrl,
              nextPageUrl: response.nextPageUrl,
              path: response.path,
              perPage: response.perPage,
              prevPageUrl: response.prevPageUrl,
              to: response.to,
              total: response.total,
            );
            _isLoadingMore = false;
          } else {
            _logAktivitasResponse = response;
            _isLoading = false;
          }
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
      if (loadMore) {
        _isLoadingMore = false;
      } else {
        _isLoading = false;
      }
    }

    notifyListeners();
  }

  /// Load log aktivitas detail by ID
  Future<void> loadLogAktivitasDetail(int id) async {
    _isLoadingDetail = true;
    _error = null;
    _selectedLogAktivitas = null;
    notifyListeners();

    try {
      final result = await _logAktivitasService.getLogAktivitasDetail(id);

      result.fold(
        (failure) {
          _error = failure.message;
          _isLoadingDetail = false;
        },
        (logAktivitas) {
          _selectedLogAktivitas = logAktivitas;
          _isLoadingDetail = false;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
      _isLoadingDetail = false;
    }

    notifyListeners();
  }

  /// Create new log aktivitas
  Future<bool> createLogAktivitas(CreateLogAktivitasRequest request) async {
    try {
      final result = await _logAktivitasService.createLogAktivitas(request);

      return result.fold(
        (failure) {
          _error = failure.message;
          notifyListeners();
          return false;
        },
        (logAktivitas) {
          // Refresh the list after successful creation
          loadLogAktivitas();
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update filter and reload data
  Future<void> updateFilter(LogAktivitasFilter newFilter) async {
    _currentFilter = newFilter;
    await loadLogAktivitas(filter: newFilter);
  }

  /// Clear filter and reload data
  Future<void> clearFilter() async {
    _currentFilter = const LogAktivitasFilter();
    await loadLogAktivitas(filter: _currentFilter);
  }

  /// Search log aktivitas
  Future<void> search(String query) async {
    final newFilter = _currentFilter.copyWith(
      search: query.isEmpty ? null : query,
      page: 1, // Reset to first page when searching
    );
    await updateFilter(newFilter);
  }

  /// Filter by aksi
  Future<void> filterByAksi(String? aksi) async {
    final newFilter = _currentFilter.copyWith(
      aksi: aksi,
      page: 1, // Reset to first page when filtering
    );
    await updateFilter(newFilter);
  }

  /// Filter by user ID
  Future<void> filterByUserId(int? userId) async {
    final newFilter = _currentFilter.copyWith(
      userId: userId,
      page: 1, // Reset to first page when filtering
    );
    await updateFilter(newFilter);
  }

  /// Filter by date range
  Future<void> filterByDateRange(String? startDate, String? endDate) async {
    final newFilter = _currentFilter.copyWith(
      startDate: startDate,
      endDate: endDate,
      page: 1, // Reset to first page when filtering
    );
    await updateFilter(newFilter);
  }

  /// Filter by model type
  Future<void> filterByModelType(String? modelType) async {
    final newFilter = _currentFilter.copyWith(
      modelType: modelType,
      page: 1, // Reset to first page when filtering
    );
    await updateFilter(newFilter);
  }

  /// Load next page
  Future<void> loadNextPage() async {
    if (hasNextPage && !_isLoadingMore) {
      await loadLogAktivitas(loadMore: true);
    }
  }

  /// Refresh current page
  Future<void> refresh() async {
    await loadLogAktivitas(filter: _currentFilter);
  }

  /// Load aksi types for filtering
  Future<void> loadAksiTypes() async {
    try {
      final result = await _logAktivitasService.getAksiTypes();
      result.fold(
        (failure) {
          // Handle failure silently or show error
        },
        (types) {
          _aksiTypes = types;
          notifyListeners();
        },
      );
    } catch (e) {
      // Handle error silently
    }
  }

  /// Load model types for filtering
  Future<void> loadModelTypes() async {
    try {
      final result = await _logAktivitasService.getModelTypes();
      result.fold(
        (failure) {
          // Handle failure silently or show error
        },
        (types) {
          _modelTypes = types;
          notifyListeners();
        },
      );
    } catch (e) {
      // Handle error silently
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear selected log aktivitas
  void clearSelectedLogAktivitas() {
    _selectedLogAktivitas = null;
    notifyListeners();
  }

  /// Get formatted aksi display name
  String getAksiDisplayName(String aksi) {
    switch (aksi.toLowerCase()) {
      case 'create':
        return 'Tambah';
      case 'update':
        return 'Ubah';
      case 'delete':
        return 'Hapus';
      case 'login':
        return 'Masuk';
      case 'logout':
        return 'Keluar';
      case 'view':
        return 'Lihat';
      case 'export':
        return 'Ekspor';
      case 'import':
        return 'Impor';
      case 'restore':
        return 'Pulihkan';
      case 'optimize':
        return 'Optimasi';
      default:
        return aksi.toUpperCase();
    }
  }

  /// Get formatted model type display name
  String getModelTypeDisplayName(String modelType) {
    switch (modelType) {
      case 'App\\Models\\Barang':
        return 'Barang';
      case 'App\\Models\\Gudang':
        return 'Gudang';
      case 'App\\Models\\AreaGudang':
        return 'Area Gudang';
      case 'App\\Models\\KategoriBarang':
        return 'Kategori Barang';
      case 'App\\Models\\User':
        return 'User';
      case 'App\\Models\\PenempatanBarang':
        return 'Penempatan Barang';
      default:
        return modelType.split('\\').last;
    }
  }
}