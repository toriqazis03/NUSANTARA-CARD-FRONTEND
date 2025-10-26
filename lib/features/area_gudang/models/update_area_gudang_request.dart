class UpdateAreaGudangRequest {
  final String? kodeArea;
  final String? namaArea;
  final String? jenisArea; // rak, lantai, khusus
  final String? gudangId;
  final double? koordinatX;
  final double? koordinatY;
  final int? kapasitasMaksimal;
  final String? deskripsi;

  UpdateAreaGudangRequest({
    this.kodeArea,
    this.namaArea,
    this.jenisArea,
    this.gudangId,
    this.koordinatX,
    this.koordinatY,
    this.kapasitasMaksimal,
    this.deskripsi,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    
    if (kodeArea != null) json['kode_area'] = kodeArea;
    if (namaArea != null) json['nama_area'] = namaArea;
    if (jenisArea != null) json['jenis_area'] = jenisArea;
    if (gudangId != null) json['gudang_id'] = gudangId;
    if (koordinatX != null) json['koordinat_x'] = koordinatX;
    if (koordinatY != null) json['koordinat_y'] = koordinatY;
    if (kapasitasMaksimal != null) json['kapasitas_maksimal'] = kapasitasMaksimal;
    if (deskripsi != null) json['deskripsi'] = deskripsi;
    
    return json;
  }

  factory UpdateAreaGudangRequest.fromJson(Map<String, dynamic> json) {
    return UpdateAreaGudangRequest(
      kodeArea: json['kode_area']?.toString(),
      namaArea: json['nama_area']?.toString(),
      jenisArea: json['jenis_area']?.toString(),
      gudangId: json['gudang_id']?.toString(),
      koordinatX: json['koordinat_x'] != null ? _parseDouble(json['koordinat_x']) : null,
      koordinatY: json['koordinat_y'] != null ? _parseDouble(json['koordinat_y']) : null,
      kapasitasMaksimal: json['kapasitas_maksimal'] != null ? _parseInt(json['kapasitas_maksimal']) : null,
      deskripsi: json['deskripsi']?.toString(),
    );
  }

  // Check if request has any data to update
  bool get hasData {
    return kodeArea != null ||
           namaArea != null ||
           jenisArea != null ||
           gudangId != null ||
           koordinatX != null ||
           koordinatY != null ||
           kapasitasMaksimal != null ||
           deskripsi != null;
  }

  // Validation methods
  List<String> get validationErrors {
    List<String> errors = [];
    
    if (kodeArea != null && kodeArea!.isEmpty) {
      errors.add('Kode area tidak boleh kosong');
    }
    if (namaArea != null && namaArea!.isEmpty) {
      errors.add('Nama area tidak boleh kosong');
    }
    if (jenisArea != null && !_isValidJenisArea(jenisArea!)) {
      errors.add('Jenis area harus salah satu dari: rak, lantai, khusus');
    }
    if (kapasitasMaksimal != null && kapasitasMaksimal! <= 0) {
      errors.add('Kapasitas maksimal harus lebih dari 0');
    }
    
    return errors;
  }

  bool get isValid => validationErrors.isEmpty;

  bool _isValidJenisArea(String jenis) {
    return ['rak', 'lantai', 'khusus'].contains(jenis.toLowerCase());
  }

  // Copy with method untuk membuat instance baru dengan perubahan
  UpdateAreaGudangRequest copyWith({
    String? kodeArea,
    String? namaArea,
    String? jenisArea,
    String? gudangId,
    double? koordinatX,
    double? koordinatY,
    int? kapasitasMaksimal,
    String? deskripsi,
  }) {
    return UpdateAreaGudangRequest(
      kodeArea: kodeArea ?? this.kodeArea,
      namaArea: namaArea ?? this.namaArea,
      jenisArea: jenisArea ?? this.jenisArea,
      gudangId: gudangId ?? this.gudangId,
      koordinatX: koordinatX ?? this.koordinatX,
      koordinatY: koordinatY ?? this.koordinatY,
      kapasitasMaksimal: kapasitasMaksimal ?? this.kapasitasMaksimal,
      deskripsi: deskripsi ?? this.deskripsi,
    );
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