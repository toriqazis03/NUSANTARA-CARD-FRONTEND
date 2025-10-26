class AreaGudang {
  final String id;
  final String kodeArea;
  final String namaArea;
  final String jenisArea; // rak, lantai, khusus
  final String gudangId;
  final String namaGudang;
  final double koordinatX;
  final double koordinatY;
  final int kapasitasMaksimal;
  final int kapasitasTerpakai;
  final bool tersedia;
  final String? deskripsi;
  final DateTime createdAt;
  final DateTime updatedAt;

  AreaGudang({
    required this.id,
    required this.kodeArea,
    required this.namaArea,
    required this.jenisArea,
    required this.gudangId,
    required this.namaGudang,
    required this.koordinatX,
    required this.koordinatY,
    required this.kapasitasMaksimal,
    required this.kapasitasTerpakai,
    required this.tersedia,
    this.deskripsi,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AreaGudang.fromJson(Map<String, dynamic> json) {
    return AreaGudang(
      id: json['id']?.toString() ?? '',
      kodeArea: json['kode_area']?.toString() ?? '',
      namaArea: json['nama_area']?.toString() ?? '',
      jenisArea: json['jenis_area']?.toString() ?? '',
      gudangId: json['gudang_id']?.toString() ?? '',
      namaGudang: json['nama_gudang']?.toString() ?? '',
      koordinatX: _parseDouble(json['koordinat_x']),
      koordinatY: _parseDouble(json['koordinat_y']),
      kapasitasMaksimal: _parseInt(json['kapasitas_maksimal']),
      kapasitasTerpakai: _parseInt(json['kapasitas_terpakai']),
      tersedia: _parseBool(json['tersedia']),
      deskripsi: json['deskripsi']?.toString(),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode_area': kodeArea,
      'nama_area': namaArea,
      'jenis_area': jenisArea,
      'gudang_id': gudangId,
      'nama_gudang': namaGudang,
      'koordinat_x': koordinatX,
      'koordinat_y': koordinatY,
      'kapasitas_maksimal': kapasitasMaksimal,
      'kapasitas_terpakai': kapasitasTerpakai,
      'tersedia': tersedia,
      'deskripsi': deskripsi,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper method untuk menghitung persentase kapasitas
  double get persentaseKapasitas {
    if (kapasitasMaksimal == 0) return 0.0;
    return (kapasitasTerpakai / kapasitasMaksimal) * 100;
  }

  // Helper method untuk status kapasitas
  String get statusKapasitas {
    final persentase = persentaseKapasitas;
    if (persentase >= 90) return 'Penuh';
    if (persentase >= 70) return 'Hampir Penuh';
    if (persentase >= 30) return 'Setengah Penuh';
    return 'Kosong';
  }

  // Helper method untuk warna status
  String get warnaStatus {
    final persentase = persentaseKapasitas;
    if (persentase >= 90) return 'red';
    if (persentase >= 70) return 'orange';
    if (persentase >= 30) return 'yellow';
    return 'green';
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

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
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
}