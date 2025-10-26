class QrCodeResponse {
  final bool success;
  final String message;
  final String? qrCode; // Made nullable since server can return null
  final String barcode;
  final String? kodeBarang;
  final String? namaBarang;

  QrCodeResponse({
    required this.success,
    required this.message,
    this.qrCode,
    required this.barcode,
    this.kodeBarang,
    this.namaBarang,
  });

  factory QrCodeResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};

    return QrCodeResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      qrCode: dataMap['qr_code']?.toString(), // Allow null
      barcode: dataMap['barcode']?.toString() ?? '',
      kodeBarang: dataMap['kode_barang']?.toString(),
      namaBarang: dataMap['nama_barang']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'qr_code': qrCode,
        'barcode': barcode,
        'kode_barang': kodeBarang,
        'nama_barang': namaBarang,
      },
    };
  }

  @override
  String toString() {
    return 'QrCodeResponse(success: $success, barcode: $barcode)';
  }
}

class ScanBarangRequest {
  final String barcode;

  ScanBarangRequest({
    required this.barcode,
  });

  Map<String, dynamic> toJson() {
    return {
      'barcode': barcode,
    };
  }

  // Validation methods
  bool get isValid {
    return validate().isEmpty;
  }

  List<String> validate() {
    final errors = <String>[];

    if (barcode.trim().isEmpty) {
      errors.add('Barcode harus diisi');
    }

    if (barcode.trim().length < 3) {
      errors.add('Barcode minimal 3 karakter');
    }

    return errors;
  }

  @override
  String toString() {
    return 'ScanBarangRequest(barcode: $barcode)';
  }
}