import 'package:flutter/material.dart';

import '../../data/models/rekomendasi_penempatan.dart';
import '../../data/services/rekomendasi_service.dart';

class RekomendasiProvider with ChangeNotifier {
  final RekomendasiService _rekomendasiService = RekomendasiService();

  // Loading states
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isUpdatingStatus = false;

  // Data
  List<RekomendasiPenempatan> _rekomendasi = [];
  RekomendasiPenempatan? _selectedRekomendasi;
  
  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  bool _hasNextPage = false;
  
  // Filtering
  String? _statusFilter;
  int? _logOptimasiFilter;
  String? _prioritasFilter;
  
  // Error handling
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isUpdatingStatus => _isUpdatingStatus;
  List<RekomendasiPenempatan> get rekomendasi => _rekomendasi;
  RekomendasiPenempatan? get selectedRekomendasi => _selectedRekomendasi;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  bool get hasNextPage => _hasNextPage;
  String? get statusFilter => _statusFilter;
  int? get logOptimasiFilter => _logOptimasiFilter;
  String? get prioritasFilter => _prioritasFilter;
  String? get errorMessage => _errorMessage;

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Set filters
  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setLogOptimasiFilter(int? logOptimasiId) {
    _logOptimasiFilter = logOptimasiId;
    notifyListeners();
  }

  void setPrioritasFilter(String? prioritas) {
    _prioritasFilter = prioritas;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _logOptimasiFilter = null;
    _prioritasFilter = null;
    notifyListeners();
  }

  // Load rekomendasi with current filters
  Future<void> loadRekomendasi({bool refresh = true}) async {
    if (refresh) {
      _isLoading = true;
      _currentPage = 1;
      _rekomendasi.clear();
    } else {
      _isLoadingMore = true;
    }
    
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _rekomendasiService.getRekommendasi(
        status: _statusFilter,
        logOptimasiId: _logOptimasiFilter,
        prioritas: _prioritasFilter,
        page: _currentPage,
      );

      final List<RekomendasiPenempatan> newRekomendasi = result['data'];
      
      if (refresh) {
        _rekomendasi = newRekomendasi;
      } else {
        _rekomendasi.addAll(newRekomendasi);
      }
      
      _totalItems = result['total'];
      final perPage = result['per_page'];
      _totalPages = (_totalItems / perPage).ceil();
      _hasNextPage = _currentPage < _totalPages;
      
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Load more rekomendasi (pagination)
  Future<void> loadMoreRekomendasi() async {
    if (!_hasNextPage || _isLoadingMore || _isLoading) return;
    
    _currentPage++;
    await loadRekomendasi(refresh: false);
  }

  // Refresh with current filters
  Future<void> refreshRekomendasi() async {
    await loadRekomendasi(refresh: true);
  }

  // Apply filters and reload
  Future<void> applyFilters({
    String? status,
    int? logOptimasiId,
    String? prioritas,
  }) async {
    _statusFilter = status;
    _logOptimasiFilter = logOptimasiId;
    _prioritasFilter = prioritas;
    
    await loadRekomendasi(refresh: true);
  }

  // Load rekomendasi by ID
  Future<void> loadRekomendasiById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedRekomendasi = await _rekomendasiService.getRekomendasiById(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update rekomendasi status
  Future<bool> updateRekomendasiStatus({
    required int id,
    required String status,
    String? catatan,
    String? catatanManager,
    String? targetPenerapan,
    int? disetujuiOleh,
  }) async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedRekomendasi = await _rekomendasiService.updateRekomendasiStatus(
        id: id,
        status: status,
        catatan: catatan,
        catatanManager: catatanManager,
        targetPenerapan: targetPenerapan,
        disetujuiOleh: disetujuiOleh,
      );

      // Update in list
      final index = _rekomendasi.indexWhere((r) => r.id == id);
      if (index != -1) {
        _rekomendasi[index] = updatedRekomendasi;
      }

      // Update selected if it's the same
      if (_selectedRekomendasi?.id == id) {
        _selectedRekomendasi = updatedRekomendasi;
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  // Approve rekomendasi
  Future<bool> approveRekomendasi({
    required int id,
    String? catatan,
    String? targetPenerapan,
    int? disetujuiOleh,
  }) async {
    return await updateRekomendasiStatus(
      id: id,
      status: 'disetujui',
      catatanManager: catatan,
      targetPenerapan: targetPenerapan,
      disetujuiOleh: disetujuiOleh,
    );
  }

  // Reject rekomendasi
  Future<bool> rejectRekomendasi({
    required int id,
    String? catatan,
    int? disetujuiOleh,
  }) async {
    return await updateRekomendasiStatus(
      id: id,
      status: 'ditolak',
      catatanManager: catatan,
      disetujuiOleh: disetujuiOleh,
    );
  }

  // Mark as implemented
  Future<bool> markAsImplemented({
    required int id,
    String? catatan,
    int? disetujuiOleh,
  }) async {
    return await updateRekomendasiStatus(
      id: id,
      status: 'diimplementasi',
      catatanManager: catatan,
      disetujuiOleh: disetujuiOleh,
    );
  }

  // Clear selected rekomendasi
  void clearSelectedRekomendasi() {
    _selectedRekomendasi = null;
    notifyListeners();
  }

  // Get rekomendasi statistics
  Map<String, int> getRekomendasiStats() {
    final stats = <String, int>{
      'total': _rekomendasi.length,
      'menunggu': 0,
      'disetujui': 0,
      'ditolak': 0,
      'diimplementasi': 0,
      'tinggi': 0,
      'sedang': 0,
      'rendah': 0,
    };

    for (final r in _rekomendasi) {
      stats[r.status] = (stats[r.status] ?? 0) + 1;
      stats[r.prioritas] = (stats[r.prioritas] ?? 0) + 1;
    }

    return stats;
  }

  // Get filtered count
  int getFilteredCount() {
    return _rekomendasi.length;
  }

  // Delete recommendation
  Future<bool> deleteRekomendasi(int id) async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _rekomendasiService.deleteRekomendasi(id);
      if (success) {
        _rekomendasi.removeWhere((r) => r.id == id);
        _totalItems = _totalItems > 0 ? _totalItems - 1 : 0;
        if (_selectedRekomendasi?.id == id) {
          _selectedRekomendasi = null;
        }
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  // Bulk approve recommendations
  Future<bool> bulkApproveRekomendasi({
    required List<int> rekomendasiIds,
    String? catatan,
  }) async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _rekomendasiService.bulkApproveRekomendasi(
        rekomendasiIds: rekomendasiIds,
        catatan: catatan,
      );
      
      // Update local state
      for (final r in _rekomendasi) {
        if (rekomendasiIds.contains(r.id)) {
          final index = _rekomendasi.indexOf(r);
          _rekomendasi[index] = RekomendasiPenempatan(
            id: r.id,
            logOptimasiId: r.logOptimasiId,
            barangId: r.barangId,
            areaGudangRekomendasi: r.areaGudangRekomendasi,
            koordinatXSpesifik: r.koordinatXSpesifik,
            koordinatYSpesifik: r.koordinatYSpesifik,
            alasan: r.alasan,
            confidenceScore: r.confidenceScore,
            algoritma: r.algoritma,
            prioritas: r.prioritas,
            status: 'disetujui',
            tanggalPersetujuan: result['tanggal_persetujuan'],
            catatan: catatan,
            catatanManager: r.catatanManager,
            targetPenerapan: r.targetPenerapan,
            disetujuiOleh: r.disetujuiOleh,
            createdAt: r.createdAt,
            updatedAt: DateTime.now(),
            barang: r.barang,
            areaGudang: r.areaGudang,
            disetujuiOlehUser: r.disetujuiOlehUser,
          );
        }
      }
      
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  // Get statistics
  Future<Map<String, dynamic>?> getStatistics({int? logOptimasiId}) async {
    try {
      return await _rekomendasiService.getStatistics(logOptimasiId: logOptimasiId);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }
}