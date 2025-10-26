import 'package:flutter/foundation.dart';

import '../models/penempatan_barang_models.dart';
import '../services/penempatan_barang_service.dart';

class PenempatanBarangProvider with ChangeNotifier {
  final PenempatanBarangService _service;

  PenempatanBarangProvider(this._service);

  // State variables
  List<PenempatanBarang> _penempatanList = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  bool _hasNextPage = false;

  // Filters
  int? _selectedGudangId;
  int? _selectedAreaGudangId;
  String? _selectedStatus;
  String? _searchQuery;

  // Selected penempatan for detail
  PenempatanBarang? _selectedPenempatan;

  // Capacity info
  KapasitasAreaResponse? _areaCapacity;
  bool _isLoadingCapacity = false;

  // Expiring items
  List<PenempatanBarang> _expiringItems = [];
  bool _isLoadingExpiring = false;

  // Getters
  List<PenempatanBarang> get penempatanList => _penempatanList;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  bool get hasNextPage => _hasNextPage;

  int? get selectedGudangId => _selectedGudangId;
  int? get selectedAreaGudangId => _selectedAreaGudangId;
  String? get selectedStatus => _selectedStatus;
  String? get searchQuery => _searchQuery;

  PenempatanBarang? get selectedPenempatan => _selectedPenempatan;
  
  KapasitasAreaResponse? get areaCapacity => _areaCapacity;
  bool get isLoadingCapacity => _isLoadingCapacity;
  
  List<PenempatanBarang> get expiringItems => _expiringItems;
  bool get isLoadingExpiring => _isLoadingExpiring;

  // Get penempatan barang list
  Future<void> getPenempatanBarang({
    int page = 1,
    bool refresh = false,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _penempatanList.clear();
    }

    if (page == 1) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getPenempatanBarang(
        page: page,
        perPage: 10,
        gudangId: _selectedGudangId,
        areaGudangId: _selectedAreaGudangId,
        status: _selectedStatus,
        search: _searchQuery,
      );

      result.fold(
        (failure) {
          _error = failure.message;
        },
        (response) {
          if (page == 1) {
            _penempatanList = response.data;
          } else {
            _penempatanList.addAll(response.data);
          }
          
          _currentPage = response.currentPage;
          _totalPages = response.lastPage;
          _totalItems = response.total;
          _hasNextPage = response.hasNextPage;
          _error = null;
        },
      );
    } catch (e) {
      _error = 'Error getting penempatan barang: $e';
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Create new penempatan barang
  Future<bool> createPenempatanBarang(CreatePenempatanBarangRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.createPenempatanBarang(request);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (penempatan) {
          _error = null;
          // Refresh the list
          getPenempatanBarang(refresh: true);
          return true;
        },
      );
    } catch (e) {
      _error = 'Error creating penempatan barang: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get penempatan barang detail
  Future<void> getPenempatanBarangById(int id) async {
    _isLoading = true;
    _error = null;
    _selectedPenempatan = null;
    notifyListeners();

    try {
      final result = await _service.getPenempatanBarangById(id);
      
      result.fold(
        (failure) {
          _error = failure.message;
        },
        (penempatan) {
          _selectedPenempatan = penempatan;
          _error = null;
        },
      );
    } catch (e) {
      _error = 'Error getting penempatan barang detail: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update penempatan barang
  Future<bool> updatePenempatanBarang(int id, UpdatePenempatanBarangRequest request) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.updatePenempatanBarang(id, request);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (penempatan) {
          _selectedPenempatan = penempatan;
          _error = null;
          // Update the item in list if exists
          final index = _penempatanList.indexWhere((item) => item.id == id);
          if (index != -1) {
            _penempatanList[index] = penempatan;
          }
          return true;
        },
      );
    } catch (e) {
      _error = 'Error updating penempatan barang: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete penempatan barang
  Future<bool> deletePenempatanBarang(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.deletePenempatanBarang(id);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          return false;
        },
        (_) {
          _error = null;
          // Remove from list
          _penempatanList.removeWhere((item) => item.id == id);
          if (_selectedPenempatan?.id == id) {
            _selectedPenempatan = null;
          }
          return true;
        },
      );
    } catch (e) {
      _error = 'Error deleting penempatan barang: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get area capacity
  Future<void> getAreaCapacity(int areaId) async {
    _isLoadingCapacity = true;
    _areaCapacity = null;
    notifyListeners();

    try {
      final result = await _service.getKapasitasArea(areaId);
      
      result.fold(
        (failure) {
          _error = failure.message;
        },
        (capacity) {
          _areaCapacity = capacity;
        },
      );
    } catch (e) {
      _error = 'Error getting area capacity: $e';
    } finally {
      _isLoadingCapacity = false;
      notifyListeners();
    }
  }

  // Get placement history for barang
  Future<List<PenempatanBarang>?> getHistoriPenempatan(int barangId) async {
    try {
      final result = await _service.getHistoriPenempatan(barangId);
      
      return result.fold(
        (failure) {
          _error = failure.message;
          notifyListeners();
          return null;
        },
        (histori) {
          return histori;
        },
      );
    } catch (e) {
      _error = 'Error getting placement history: $e';
      notifyListeners();
      return null;
    }
  }

  // Get items approaching expiry
  Future<void> getBarangMendekatiKadaluarsa({int hari = 7}) async {
    _isLoadingExpiring = true;
    _expiringItems.clear();
    notifyListeners();

    try {
      final result = await _service.getBarangMendekatiKadaluarsa(hari: hari);
      
      result.fold(
        (failure) {
          _error = failure.message;
        },
        (items) {
          _expiringItems = items;
        },
      );
    } catch (e) {
      _error = 'Error getting expiring items: $e';
    } finally {
      _isLoadingExpiring = false;
      notifyListeners();
    }
  }

  // Load next page
  Future<void> loadNextPage() async {
    if (_hasNextPage && !_isLoadingMore) {
      await getPenempatanBarang(page: _currentPage + 1);
    }
  }

  // Set filters
  void setGudangFilter(int? gudangId) {
    _selectedGudangId = gudangId;
    getPenempatanBarang(refresh: true);
  }

  void setAreaGudangFilter(int? areaGudangId) {
    _selectedAreaGudangId = areaGudangId;
    getPenempatanBarang(refresh: true);
  }

  void setStatusFilter(String? status) {
    _selectedStatus = status;
    getPenempatanBarang(refresh: true);
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    getPenempatanBarang(refresh: true);
  }

  // Clear filters
  void clearFilters() {
    _selectedGudangId = null;
    _selectedAreaGudangId = null;
    _selectedStatus = null;
    _searchQuery = null;
    getPenempatanBarang(refresh: true);
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear selected penempatan
  void clearSelectedPenempatan() {
    _selectedPenempatan = null;
    notifyListeners();
  }
}