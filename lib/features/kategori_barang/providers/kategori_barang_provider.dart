import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../models/models.dart';
import '../services/kategori_barang_service.dart';

class KategoriBarangProvider extends ChangeNotifier {
  final KategoriBarangService _service;

  KategoriBarangStatsResponse? _stats;
  List<KategoriBarang> _kategoriBarangList = [];
  List<ActiveKategoriBarang> _activeKategoriBarangList = [];
  KategoriBarang? _selectedKategoriBarang;
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  String? _error;

  // Pagination
  int _currentPage = 1;
  int _perPage = 10;
  int _totalItems = 0;
  int _totalPages = 0;
  bool _hasNextPage = false;

  // Filters
  String? _searchQuery;
  bool? _filterAktif;
  String _sortBy = 'nama_kategori';
  String _sortOrder = 'asc';

  KategoriBarangProvider(this._service);

  // Getters
  KategoriBarangStatsResponse? get stats => _stats;
  List<KategoriBarang> get kategoriBarangList => _kategoriBarangList;
  List<ActiveKategoriBarang> get activeKategoriBarangList => _activeKategoriBarangList;
  KategoriBarang? get selectedKategoriBarang => _selectedKategoriBarang;
  
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  String? get error => _error;

  // Pagination getters
  int get currentPage => _currentPage;
  int get perPage => _perPage;
  int get totalItems => _totalItems;
  int get totalPages => _totalPages;
  bool get hasNextPage => _hasNextPage;

  // Filter getters
  String? get searchQuery => _searchQuery;
  bool? get filterAktif => _filterAktif;
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;

  // Get kategori barang with filters and pagination
  Future<void> getKategoriBarang({
    int? page,
    int? perPage,
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _currentPage = 1;
      _kategoriBarangList.clear();
      _error = null;
    }

    _isLoading = page == null || page == 1;
    _isLoadingMore = page != null && page > 1;
    notifyListeners();

    try {
      final result = await _service.getKategoriBarang(
        page: page ?? _currentPage,
        perPage: perPage ?? _perPage,
        search: _searchQuery,
        aktif: _filterAktif,
      );

      result.fold(
        (failure) {
          _error = failure.message;
        },
        (response) {
          if (isRefresh || _currentPage == 1) {
            _kategoriBarangList = response.data;
          } else {
            _kategoriBarangList.addAll(response.data);
          }

          _currentPage = response.currentPage;
          _perPage = response.perPage;
          _totalItems = response.total;
          _totalPages = response.lastPage;
          _hasNextPage = response.hasNextPage;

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

  // Get kategori barang stats
  Future<void> getKategoriBarangStats() async {
    try {
      final result = await _service.getKategoriBarangStats();
      
      result.fold(
        (failure) {
          _error = failure.message;
        },
        (stats) {
          _stats = stats;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  // Get active kategori barang for dropdown
  Future<void> getActiveKategoriBarang() async {
    try {
      final result = await _service.getActiveKategoriBarang();
      
      result.fold(
        (failure) {
          _error = failure.message;
        },
        (response) {
          _activeKategoriBarangList = response.data;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
    }
    
    // Use post frame callback to avoid setState during build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  // Get kategori barang by ID
  Future<void> getKategoriBarangById(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getKategoriBarangById(id);
      
      result.fold(
        (failure) {
          _error = failure.message;
          _selectedKategoriBarang = null;
        },
        (kategoriBarang) {
          _selectedKategoriBarang = kategoriBarang;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
      _selectedKategoriBarang = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create kategori barang
  Future<bool> createKategoriBarang(CreateKategoriBarangRequest request) async {
    _isCreating = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.createKategoriBarang(request);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (kategoriBarang) {
          _kategoriBarangList.insert(0, kategoriBarang);
          getKategoriBarangStats();
          _error = null;
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Update kategori barang
  Future<bool> updateKategoriBarang(String id, UpdateKategoriBarangRequest request) async {
    _isUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.updateKategoriBarang(id, request);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (kategoriBarang) {
          final index = _kategoriBarangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _kategoriBarangList[index] = kategoriBarang;
          }
          
          if (_selectedKategoriBarang?.id.toString() == id) {
            _selectedKategoriBarang = kategoriBarang;
          }
          
          getKategoriBarangStats();
          _error = null;
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Delete kategori barang
  Future<bool> deleteKategoriBarang(String id) async {
    _isDeleting = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.deleteKategoriBarang(id);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (success) {
          _kategoriBarangList.removeWhere((item) => item.id.toString() == id);
          
          if (_selectedKategoriBarang?.id.toString() == id) {
            _selectedKategoriBarang = null;
          }
          
          getKategoriBarangStats();
          _error = null;
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // Toggle kategori barang status
  Future<bool> toggleKategoriBarangStatus(String id) async {
    _error = null;
    notifyListeners();

    try {
      final result = await _service.toggleKategoriBarangStatus(id);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (kategoriBarang) {
          final index = _kategoriBarangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _kategoriBarangList[index] = kategoriBarang;
          }
          
          if (_selectedKategoriBarang?.id.toString() == id) {
            _selectedKategoriBarang = kategoriBarang;
          }
          
          getKategoriBarangStats();
          _error = null;
          return true;
        },
      );
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      notifyListeners();
    }
  }

  // Load more data
  Future<void> loadMore() async {
    if (!_hasNextPage || _isLoadingMore) return;
    await getKategoriBarang(page: _currentPage + 1);
  }

  // Refresh data
  Future<void> refresh() async {
    await getKategoriBarang(page: 1, isRefresh: true);
  }

  // Set search query
  void setSearchQuery(String? query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Set aktif filter
  void setFilterAktif(bool? aktif) {
    _filterAktif = aktif;
    notifyListeners();
  }

  // Set sort parameters
  void setSortParameters(String sortBy, String sortOrder) {
    _sortBy = sortBy;
    _sortOrder = sortOrder;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear selected kategori barang
  void clearSelectedKategoriBarang() {
    _selectedKategoriBarang = null;
    notifyListeners();
  }

  // Reset provider state
  void reset() {
    _kategoriBarangList.clear();
    _activeKategoriBarangList.clear();
    _selectedKategoriBarang = null;
    _stats = null;
    _error = null;
    _currentPage = 1;
    _searchQuery = null;
    _filterAktif = null;
    _sortBy = 'nama_kategori';
    _sortOrder = 'asc';
    notifyListeners();
  }
}