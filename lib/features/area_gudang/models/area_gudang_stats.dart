class AreaGudangStatsResponse {
  final int totalArea;
  final int totalAreaRak;
  final int totalAreaLantai;
  final int totalAreaKhusus;
  final int totalAreaTersedia;
  final int totalAreaTidakTersedia;
  final int totalKapasitasMaksimal;
  final int totalKapasitasTerpakai;
  final double persentaseKapasitas;
  final Map<String, int> areaPerGudang;
  final Map<String, int> kapasitasPerJenis;
  final String? message;
  final bool success;

  AreaGudangStatsResponse({
    required this.totalArea,
    required this.totalAreaRak,
    required this.totalAreaLantai,
    required this.totalAreaKhusus,
    required this.totalAreaTersedia,
    required this.totalAreaTidakTersedia,
    required this.totalKapasitasMaksimal,
    required this.totalKapasitasTerpakai,
    required this.persentaseKapasitas,
    required this.areaPerGudang,
    required this.kapasitasPerJenis,
    this.message,
    required this.success,
  });

  factory AreaGudangStatsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    
    return AreaGudangStatsResponse(
      totalArea: _parseInt(data['total_area']),
      totalAreaRak: _parseInt(data['total_area_rak']),
      totalAreaLantai: _parseInt(data['total_area_lantai']),
      totalAreaKhusus: _parseInt(data['total_area_khusus']),
      totalAreaTersedia: _parseInt(data['total_area_tersedia']),
      totalAreaTidakTersedia: _parseInt(data['total_area_tidak_tersedia']),
      totalKapasitasMaksimal: _parseInt(data['total_kapasitas_maksimal']),
      totalKapasitasTerpakai: _parseInt(data['total_kapasitas_terpakai']),
      persentaseKapasitas: _parseDouble(data['persentase_kapasitas']),
      areaPerGudang: _parseMapStringInt(data['area_per_gudang']),
      kapasitasPerJenis: _parseMapStringInt(data['kapasitas_per_jenis']),
      message: json['message']?.toString(),
      success: _parseBool(json['success'] ?? true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'total_area': totalArea,
        'total_area_rak': totalAreaRak,
        'total_area_lantai': totalAreaLantai,
        'total_area_khusus': totalAreaKhusus,
        'total_area_tersedia': totalAreaTersedia,
        'total_area_tidak_tersedia': totalAreaTidakTersedia,
        'total_kapasitas_maksimal': totalKapasitasMaksimal,
        'total_kapasitas_terpakai': totalKapasitasTerpakai,
        'persentase_kapasitas': persentaseKapasitas,
        'area_per_gudang': areaPerGudang,
        'kapasitas_per_jenis': kapasitasPerJenis,
      },
      'message': message,
      'success': success,
    };
  }

  // Helper getters untuk UI
  double get persentaseAreaTersedia {
    if (totalArea == 0) return 0.0;
    return (totalAreaTersedia / totalArea) * 100;
  }

  String get statusOverallKapasitas {
    if (persentaseKapasitas >= 90) return 'Hampir Penuh';
    if (persentaseKapasitas >= 70) return 'Cukup Penuh';
    if (persentaseKapasitas >= 30) return 'Normal';
    return 'Banyak Kosong';
  }

  String get warnaStatusKapasitas {
    if (persentaseKapasitas >= 90) return 'red';
    if (persentaseKapasitas >= 70) return 'orange';
    if (persentaseKapasitas >= 30) return 'yellow';
    return 'green';
  }

  // Data untuk chart/grafik
  Map<String, int> get jenisAreaChart => {
    'Rak': totalAreaRak,
    'Lantai': totalAreaLantai,
    'Khusus': totalAreaKhusus,
  };

  Map<String, int> get statusAreaChart => {
    'Tersedia': totalAreaTersedia,
    'Tidak Tersedia': totalAreaTidakTersedia,
  };

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  static Map<String, int> _parseMapStringInt(dynamic value) {
    if (value == null) return {};
    if (value is Map<String, dynamic>) {
      Map<String, int> result = {};
      value.forEach((key, val) {
        result[key] = _parseInt(val);
      });
      return result;
    }
    return {};
  }
}