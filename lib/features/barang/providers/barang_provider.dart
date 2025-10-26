import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../models/barang_scan_result.dart';
import '../models/models.dart';
import '../services/barang_service.dart';

class BarangProvider with ChangeNotifier {
  final BarangService _service;

  BarangProvider(this._service);

  // State variables
  List<Barang> _barangList = [];
  BarangStatsResponse? _stats;
  Barang? _selectedBarang;
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  bool _isToggling = false;
  bool _isScanning = false;
  bool _isGeneratingQr = false;
  
  String? _error;
  String? _createError;
  String? _updateError;
  String? _deleteError;

  // Pagination variables
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  bool _hasNextPage = false;

  // Filter variables
  String _searchQuery = '';
  String? _filterGudangId;
  String? _filterAreaGudangId;
  String? _filterKategoriId;
  String? _filterJenis;
  bool? _filterTersedia;
  String _sortBy = 'nama_barang';
  String _sortOrder = 'asc';

  // Getters
  List<Barang> get barangList => _barangList;
  BarangStatsResponse? get stats => _stats;
  Barang? get selectedBarang => _selectedBarang;
  
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get isToggling => _isToggling;
  bool get isScanning => _isScanning;
  bool get isGeneratingQr => _isGeneratingQr;
  
  String? get error => _error;
  String? get createError => _createError;
  String? get updateError => _updateError;
  String? get deleteError => _deleteError;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  bool get hasNextPage => _hasNextPage;

  String get searchQuery => _searchQuery;
  String? get filterGudangId => _filterGudangId;
  String? get filterAreaGudangId => _filterAreaGudangId;
  String? get filterKategoriId => _filterKategoriId;
  String? get filterKategoriBarangId => _filterKategoriId;
  int? get filterKategoriBarangIdInt => _filterKategoriId != null ? int.tryParse(_filterKategoriId!) : null;
  String? get filterJenis => _filterJenis;
  String? get filterPrioritas => _filterJenis;
  bool? get filterTersedia => _filterTersedia;
  bool? get filterAktif => _filterTersedia;
  bool? get filterMudahPecah => null; // Not implemented yet
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;

  // Get barang list with filters and pagination
  Future<void> getBarang({
    int page = 1,
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      _currentPage = 1;
      _barangList.clear();
      _error = null;
    }

    if (page == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    notifyListeners();

    try {
      final result = await _service.getBarang(
        page: page,
        perPage: 10,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        kategoriBarangId: _filterKategoriId != null ? int.tryParse(_filterKategoriId!) : null,
        aktif: _filterTersedia,
        prioritas: _filterJenis,
        mudahPecah: null, // Optional filter we don't use yet
      );

      result.fold(
        (failure) {
          _error = failure.message;
        },
        (response) {
          if (isRefresh || page == 1) {
            _barangList = response.data;
          } else {
            _barangList.addAll(response.data);
          }

          _currentPage = response.currentPage;
          _totalPages = response.totalPages;
          _totalItems = response.total;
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

  // Get barang stats
  Future<void> getBarangStats() async {
    try {
      final result = await _service.getBarangStats();
      
      result.fold(
        (failure) {
          // Silently fail for stats - don't block the UI
          print('Exception getting barang stats: ${failure.message}');
          _stats = null;
        },
        (stats) {
          _stats = stats;
        },
      );
      
      notifyListeners();
    } catch (e) {
      // Silently fail for stats - don't block the UI
      print('Exception getting barang stats: ${e.toString()}');
      _stats = null;
      notifyListeners();
    }
  }

  // Get barang by ID
  Future<void> getBarangById(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getBarangById(id);
      
      result.fold(
        (failure) {
          _error = failure.message;
          _selectedBarang = null;
        },
        (barang) {
          _selectedBarang = barang;
          _error = null;
        },
      );
    } catch (e) {
      _error = e.toString();
      _selectedBarang = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create barang
  Future<bool> createBarang(CreateBarangRequest request) async {
    _isCreating = true;
    _createError = null;
    notifyListeners();

    try {
      final result = await _service.createBarang(request);
      
      return result.fold(
        (failure) {
          _createError = failure.message;
          return false;
        },
        (barang) {
          _barangList.insert(0, barang);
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

  // Update barang
  Future<bool> updateBarang(String id, UpdateBarangRequest request) async {
    _isUpdating = true;
    _updateError = null;
    notifyListeners();

    try {
      final result = await _service.updateBarang(id, request);
      
      return result.fold(
        (failure) {
          _updateError = failure.message;
          return false;
        },
        (barang) {
          final index = _barangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _barangList[index] = barang;
          }
          
          if (_selectedBarang?.id.toString() == id) {
            _selectedBarang = barang;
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

  // Delete barang
  Future<bool> deleteBarang(String id) async {
    _isDeleting = true;
    _deleteError = null;
    notifyListeners();

    try {
      final result = await _service.deleteBarang(id);
      
      return result.fold(
        (failure) {
          _deleteError = failure.message;
          return false;
        },
        (success) {
          _barangList.removeWhere((item) => item.id.toString() == id);
          
          if (_selectedBarang?.id.toString() == id) {
            _selectedBarang = null;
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

  // Toggle barang status
  Future<bool> toggleBarangStatus(String id) async {
    _isToggling = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.toggleBarangStatus(id);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (barang) {
          final index = _barangList.indexWhere((item) => item.id.toString() == id);
          if (index != -1) {
            _barangList[index] = barang;
          }
          
          if (_selectedBarang?.id.toString() == id) {
            _selectedBarang = barang;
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

  // Scan barang by QR code
  Future<Barang?> scanBarang(String qrCode) async {
    _isScanning = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.searchBarangByCode(qrCode); // Use search instead of scan for old method
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return null;
        },
        (barang) {
          _selectedBarang = barang;
          _error = null;
          return barang;
        },
      );
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  // Scan barang QR code with string barcode
  Future<BarangScanResult?> scanBarangByCode(String barcode) async {
    final request = ScanBarangRequest(barcode: barcode);
    return await scanBarangScan(request);
  }

  // Scan barang QR code
  Future<BarangScanResult?> scanBarangScan(ScanBarangRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.scanBarang(request);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return null;
        },
        (barang) {
          _error = null;
          return barang;
        },
      );
    } catch (e) {
      _error = 'Error scanning barang: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search barang by code (deprecated, use scanBarang instead)
  Future<Barang?> searchBarangByCode(String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.searchBarangByCode(code);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return null;
        },
        (barang) {
          _selectedBarang = barang;
          _error = null;
          return barang;
        },
      );
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate QR code for barang
  Future<QrCodeResponse?> generateQrCode(String barangId, {bool notify = true}) async {
    _isGeneratingQr = true;
    _error = null;
    if (notify) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }

    try {
      final result = await _service.generateQrCode(barangId);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return null;
        },
        (qrResponse) {
          _error = null;
          return qrResponse;
        },
      );
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isGeneratingQr = false;
      if (notify) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      }
    }
  }

  // Generate barang QR code (alias for generateQrCode)
  Future<QrCodeResponse?> generateBarangQrCode(String barangId) async {
    return await generateQrCode(barangId, notify: false);
  }

  // Scan QR code (alias for scanBarang)
  Future<Barang?> scanQrCode(String qrCode) async {
    return await scanBarang(qrCode);
  }

  // Search by code (alias for searchBarangByCode)
  Future<Barang?> searchByCode(String code) async {
    return await searchBarangByCode(code);
  }

  // Load next page
  Future<void> loadNextPage() async {
    if (_hasNextPage && !_isLoadingMore) {
      await getBarang(page: _currentPage + 1);
    }
  }

  // Load more barang (alias for loadNextPage)
  Future<void> loadMoreBarang() async {
    await loadNextPage();
  }

  // Refresh data
  Future<void> refreshData() async {
    await getBarang(page: 1, isRefresh: true);
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Set gudang filter
  void setFilterGudangId(String? gudangId) {
    _filterGudangId = gudangId;
    notifyListeners();
  }

  // Set area gudang filter
  void setFilterAreaGudangId(String? areaGudangId) {
    _filterAreaGudangId = areaGudangId;
    notifyListeners();
  }

  // Set kategori filter
  void setFilterKategoriId(String? kategoriId) {
    _filterKategoriId = kategoriId;
    notifyListeners();
  }

  // Set kategori barang filter (alias for setFilterKategoriId)
  void setFilterKategoriBarangId(int? kategoriId) {
    setFilterKategoriId(kategoriId?.toString());
  }

  // Set jenis filter
  void setFilterJenis(String? jenis) {
    _filterJenis = jenis;
    notifyListeners();
  }

  // Set prioritas filter (alias for setFilterJenis)
  void setFilterPrioritas(String? prioritas) {
    setFilterJenis(prioritas);
  }

  // Set tersedia filter
  void setFilterTersedia(bool? tersedia) {
    _filterTersedia = tersedia;
    notifyListeners();
  }

  // Set aktif filter (alias for setFilterTersedia)
  void setFilterAktif(bool? aktif) {
    setFilterTersedia(aktif);
  }

  // Set mudah pecah filter (placeholder)
  void setFilterMudahPecah(bool? mudahPecah) {
    // Not implemented yet, just notify listeners for UI consistency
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
    _filterAreaGudangId = null;
    _filterKategoriId = null;
    _filterJenis = null;
    _filterTersedia = null;
    notifyListeners();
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

  // Clear selected barang
  void clearSelectedBarang() {
    _selectedBarang = null;
    notifyListeners();
  }

  // Reset all state
  void reset() {
    _barangList.clear();
    _selectedBarang = null;
    _stats = null;
    _error = null;
    _createError = null;
    _updateError = null;
    _deleteError = null;
    _currentPage = 1;
    _searchQuery = '';
    _filterGudangId = null;
    _filterAreaGudangId = null;
    _filterKategoriId = null;
    _filterJenis = null;
    _filterTersedia = null;
    _sortBy = 'nama_barang';
    _sortOrder = 'asc';
    notifyListeners();
  }
}