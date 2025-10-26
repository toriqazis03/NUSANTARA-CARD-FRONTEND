class Barang {
  final int id;
  final String kodeBarang;
  final String namaBarang;
  final int kategoriBarangId;
  final String? namaKategori;
  final double panjang;
  final double lebar;
  final double tinggi;
  final double berat;
  final bool mudahPecah;
  final String prioritas; // rendah, sedang, tinggi
  final String? deskripsi;
  final bool aktif;
  final String? qrCode;
  final String? barcode;
  final DateTime createdAt;
  final DateTime updatedAt;

  Barang({
    required this.id,
    required this.kodeBarang,
    required this.namaBarang,
    required this.kategoriBarangId,
    this.namaKategori,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.berat,
    required this.mudahPecah,
    required this.prioritas,
    this.deskripsi,
    required this.aktif,
    this.qrCode,
    this.barcode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Barang.fromJson(Map<String, dynamic> json) {
    return Barang(
      id: _parseInt(json['id']),
      kodeBarang: json['kode_barang']?.toString() ?? '',
      namaBarang: json['nama_barang']?.toString() ?? '',
      kategoriBarangId: _parseInt(json['kategori_barang_id']),
      namaKategori: json['nama_kategori']?.toString(),
      panjang: _parseDouble(json['panjang']),
      lebar: _parseDouble(json['lebar']),
      tinggi: _parseDouble(json['tinggi']),
      berat: _parseDouble(json['berat']),
      mudahPecah: _parseBool(json['mudah_pecah']),
      prioritas: json['prioritas']?.toString() ?? 'sedang',
      deskripsi: json['deskripsi']?.toString(),
      aktif: _parseBool(json['aktif']),
      qrCode: json['qr_code']?.toString(),
      barcode: json['barcode']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode_barang': kodeBarang,
      'nama_barang': namaBarang,
      'kategori_barang_id': kategoriBarangId,
      'nama_kategori': namaKategori,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      'berat': berat,
      'mudah_pecah': mudahPecah,
      'prioritas': prioritas,
      'deskripsi': deskripsi,
      'aktif': aktif,
      'qr_code': qrCode,
      'barcode': barcode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper methods
  double get volume => panjang * lebar * tinggi;
  
  String get statusText => aktif ? 'Aktif' : 'Nonaktif';
  
  String get prioritasText {
    switch (prioritas.toLowerCase()) {
      case 'rendah':
        return 'Rendah';
      case 'sedang':
        return 'Sedang';
      case 'tinggi':
        return 'Tinggi';
      default:
        return 'Sedang';
    }
  }

  String get mudahPecahText => mudahPecah ? 'Ya' : 'Tidak';

  // Safe parsing methods
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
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

  @override
  String toString() {
    return 'Barang(id: $id, kodeBarang: $kodeBarang, namaBarang: $namaBarang, kategori: $namaKategori)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Barang && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}