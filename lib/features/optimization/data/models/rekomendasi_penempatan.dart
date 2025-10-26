import 'dart:convert';

class RekomendasiPenempatan {
  final int id;
  final int logOptimasiId;
  final int barangId;
  final int areaGudangRekomendasi;
  final double? koordinatXSpesifik;
  final double? koordinatYSpesifik;
  final String alasan;
  final double? confidenceScore;
  final String algoritma;
  final String prioritas;
  final String status;
  final String? tanggalPersetujuan;
  final String? catatan;
  final String? catatanManager;
  final String? targetPenerapan;
  final int? disetujuiOleh;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Relations from API
  final BarangRekomendasi? barang;
  final AreaGudangRekomendasi? areaGudang;
  final UserRekomendasi? disetujuiOlehUser;

  RekomendasiPenempatan({
    required this.id,
    required this.logOptimasiId,
    required this.barangId,
    required this.areaGudangRekomendasi,
    this.koordinatXSpesifik,
    this.koordinatYSpesifik,
    required this.alasan,
    this.confidenceScore,
    required this.algoritma,
    required this.prioritas,
    required this.status,
    this.tanggalPersetujuan,
    this.catatan,
    this.catatanManager,
    this.targetPenerapan,
    this.disetujuiOleh,
    required this.createdAt,
    required this.updatedAt,
    this.barang,
    this.areaGudang,
    this.disetujuiOlehUser,
  });

  factory RekomendasiPenempatan.fromJson(Map<String, dynamic> json) {
    return RekomendasiPenempatan(
      id: json['id'] ?? 0,
      logOptimasiId: json['log_optimasi_id'] ?? 0,
      barangId: json['barang_id'] ?? 0,
      areaGudangRekomendasi: json['area_gudang_rekomendasi']?.runtimeType == int 
        ? json['area_gudang_rekomendasi'] 
        : (json['area_gudang_rekomendasi'] is Map 
          ? json['area_gudang_rekomendasi']['id'] 
          : 0),
      koordinatXSpesifik: json['koordinat_x_spesifik'] != null 
        ? double.tryParse(json['koordinat_x_spesifik'].toString())
        : null,
      koordinatYSpesifik: json['koordinat_y_spesifik'] != null 
        ? double.tryParse(json['koordinat_y_spesifik'].toString())
        : null,
      alasan: json['alasan']?.toString() ?? '',
      confidenceScore: json['confidence_score'] != null 
        ? double.tryParse(json['confidence_score'].toString())
        : null,
      algoritma: json['algoritma']?.toString() ?? '',
      prioritas: json['prioritas']?.toString() ?? 'sedang',
      status: json['status']?.toString() ?? 'menunggu',
      tanggalPersetujuan: json['tanggal_persetujuan']?.toString(),
      catatan: json['catatan']?.toString(),
      catatanManager: json['catatan_manager']?.toString(),
      targetPenerapan: json['target_penerapan']?.toString(),
      // disetujui_oleh can be either an int id, a nested user object, or a JSON string.
      // Normalize both forms into disetujuiOleh (int?) and disetujuiOlehUser (UserRekomendasi?).
      disetujuiOleh: (() {
        final val = json['disetujui_oleh'];
        if (val == null) return null;
        if (val is int) return val;
        if (val is Map) return val['id'] is int ? val['id'] : int.tryParse(val['id']?.toString() ?? '');
        if (val is String) {
          // try parse as int first
          final tryInt = int.tryParse(val);
          if (tryInt != null) return tryInt;
          // try parse JSON string
          try {
            final parsed = jsonDecode(val);
            if (parsed is Map && parsed['id'] != null) {
              return parsed['id'] is int ? parsed['id'] : int.tryParse(parsed['id']?.toString() ?? '');
            }
          } catch (_) {}
        }
        return null;
      })(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      barang: json['barang'] != null ? BarangRekomendasi.fromJson(json['barang']) : null,
      areaGudang: json['area_gudang_rekomendasi'] is Map 
        ? AreaGudangRekomendasi.fromJson(json['area_gudang_rekomendasi']) 
        : null,
      // The API sometimes returns the approver as `disetujui_oleh` (object) or as
      // a separate `disetujui_oleh_user` field. Prefer `disetujui_oleh_user` when
      // present, otherwise if `disetujui_oleh` is an object use that.
      disetujuiOlehUser: (() {
        if (json['disetujui_oleh_user'] != null) {
          try {
            return UserRekomendasi.fromJson(json['disetujui_oleh_user']);
          } catch (_) {
            return null;
          }
        }

        final val = json['disetujui_oleh'];
        if (val != null) {
          if (val is Map) {
            try {
              return UserRekomendasi.fromJson(Map<String, dynamic>.from(val));
            } catch (_) {
              return null;
            }
          }
          if (val is String) {
            // maybe a JSON string representing the user
            try {
              final parsed = jsonDecode(val);
              if (parsed is Map) return UserRekomendasi.fromJson(Map<String, dynamic>.from(parsed));
            } catch (_) {}
          }
        }

        return null;
      })(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'log_optimasi_id': logOptimasiId,
      'barang_id': barangId,
      'area_gudang_rekomendasi': areaGudangRekomendasi,
      if (koordinatXSpesifik != null) 'koordinat_x_spesifik': koordinatXSpesifik,
      if (koordinatYSpesifik != null) 'koordinat_y_spesifik': koordinatYSpesifik,
      'alasan': alasan,
      if (confidenceScore != null) 'confidence_score': confidenceScore,
      'algoritma': algoritma,
      'prioritas': prioritas,
      'status': status,
      if (tanggalPersetujuan != null) 'tanggal_persetujuan': tanggalPersetujuan,
      if (catatan != null) 'catatan': catatan,
      if (catatanManager != null) 'catatan_manager': catatanManager,
      if (targetPenerapan != null) 'target_penerapan': targetPenerapan,
      if (disetujuiOleh != null) 'disetujui_oleh': disetujuiOleh,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get statusDisplayName {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'disetujui':
        return 'Disetujui';
      case 'ditolak':
        return 'Ditolak';
      case 'diimplementasi':
        return 'Implementasi';
      default:
        return status;
    }
  }

  String get prioritasDisplayName {
    switch (prioritas) {
      case 'tinggi':
        return 'Tinggi';
      case 'sedang':
        return 'Sedang';
      case 'rendah':
        return 'Rendah';
      default:
        return prioritas;
    }
  }
}

// Supporting models
class BarangRekomendasi {
  final int id;
  final String kodeBarang;
  final String namaBarang;

  BarangRekomendasi({
    required this.id,
    required this.kodeBarang,
    required this.namaBarang,
  });

  factory BarangRekomendasi.fromJson(Map<String, dynamic> json) {
    return BarangRekomendasi(
      id: json['id'] ?? 0,
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
    );
  }
}

class AreaGudangRekomendasi {
  final int id;
  final String kodeArea;
  final String namaArea;

  AreaGudangRekomendasi({
    required this.id,
    required this.kodeArea,
    required this.namaArea,
  });

  factory AreaGudangRekomendasi.fromJson(Map<String, dynamic> json) {
    return AreaGudangRekomendasi(
      id: json['id'] ?? 0,
      kodeArea: json['kode_area']?.toString() ?? '',
      namaArea: json['nama_area']?.toString() ?? '',
    );
  }
}

class UserRekomendasi {
  final int id;
  final String nama;
  final String email;

  UserRekomendasi({
    required this.id,
    required this.nama,
    required this.email,
  });

  factory UserRekomendasi.fromJson(Map<String, dynamic> json) {
    return UserRekomendasi(
      id: json['id'] ?? 0,
      nama: json['nama']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}