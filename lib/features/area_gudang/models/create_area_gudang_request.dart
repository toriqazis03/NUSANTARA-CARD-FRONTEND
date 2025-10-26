class CreateAreaGudangRequest {
  final String kodeArea;
  final String namaArea;
  final String jenisArea; // rak, lantai, khusus
  final String gudangId;
  final double koordinatX;
  final double koordinatY;
  final int kapasitasMaksimal;
  final String? deskripsi;

  CreateAreaGudangRequest({
    required this.kodeArea,
    required this.namaArea,
    required this.jenisArea,
    required this.gudangId,
    required this.koordinatX,
    required this.koordinatY,
    required this.kapasitasMaksimal,
    this.deskripsi,
  });

  Map<String, dynamic> toJson() {
    return {
      'kode_area': kodeArea,
      'nama_area': namaArea,
      'jenis_area': jenisArea,
      'gudang_id': gudangId,
      'koordinat_x': koordinatX,
      'koordinat_y': koordinatY,
      'kapasitas_maksimal': kapasitasMaksimal,
      'deskripsi': deskripsi,
    };
  }

  factory CreateAreaGudangRequest.fromJson(Map<String, dynamic> json) {
    return CreateAreaGudangRequest(
      kodeArea: json['kode_area']?.toString() ?? '',
      namaArea: json['nama_area']?.toString() ?? '',
      jenisArea: json['jenis_area']?.toString() ?? '',
      gudangId: json['gudang_id']?.toString() ?? '',
      koordinatX: _parseDouble(json['koordinat_x']),
      koordinatY: _parseDouble(json['koordinat_y']),
      kapasitasMaksimal: _parseInt(json['kapasitas_maksimal']),
      deskripsi: json['deskripsi']?.toString(),
    );
  }

  // Validation methods
  bool get isValid {
    return kodeArea.isNotEmpty &&
           namaArea.isNotEmpty &&
           jenisArea.isNotEmpty &&
           gudangId.isNotEmpty &&
           kapasitasMaksimal > 0;
  }

  List<String> get validationErrors {
    List<String> errors = [];
    
    if (kodeArea.isEmpty) {
      errors.add('Kode area tidak boleh kosong');
    }
    if (namaArea.isEmpty) {
      errors.add('Nama area tidak boleh kosong');
    }
    if (jenisArea.isEmpty) {
      errors.add('Jenis area harus dipilih');
    }
    if (gudangId.isEmpty) {
      errors.add('Gudang harus dipilih');
    }
    if (kapasitasMaksimal <= 0) {
      errors.add('Kapasitas maksimal harus lebih dari 0');
    }
    if (!_isValidJenisArea(jenisArea)) {
      errors.add('Jenis area harus salah satu dari: rak, lantai, khusus');
    }
    
    return errors;
  }

  bool _isValidJenisArea(String jenis) {
    return ['rak', 'lantai', 'khusus'].contains(jenis.toLowerCase());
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
}