class KategoriBarang {
  final int id;
  final String namaKategori;
  final String kodeKategori;
  final String? deskripsi;
  final bool aktif;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? jumlahBarang; // Additional field for stats

  KategoriBarang({
    required this.id,
    required this.namaKategori,
    required this.kodeKategori,
    this.deskripsi,
    required this.aktif,
    required this.createdAt,
    required this.updatedAt,
    this.jumlahBarang,
  });

  factory KategoriBarang.fromJson(Map<String, dynamic> json) {
    return KategoriBarang(
      id: _parseInt(json['id']),
      namaKategori: json['nama_kategori']?.toString() ?? '',
      kodeKategori: json['kode_kategori']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      aktif: _parseBool(json['aktif']),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      jumlahBarang: _parseIntNullable(json['jumlah_barang']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
      'kode_kategori': kodeKategori,
      'deskripsi': deskripsi,
      'aktif': aktif,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (jumlahBarang != null) 'jumlah_barang': jumlahBarang,
    };
  }

  // Safe parsing methods
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _parseIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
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

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  // Helper methods
  String get statusText => aktif ? 'Aktif' : 'Nonaktif';
  
  String get displayName => '$kodeKategori - $namaKategori';

  KategoriBarang copyWith({
    int? id,
    String? namaKategori,
    String? kodeKategori,
    String? deskripsi,
    bool? aktif,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? jumlahBarang,
  }) {
    return KategoriBarang(
      id: id ?? this.id,
      namaKategori: namaKategori ?? this.namaKategori,
      kodeKategori: kodeKategori ?? this.kodeKategori,
      deskripsi: deskripsi ?? this.deskripsi,
      aktif: aktif ?? this.aktif,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      jumlahBarang: jumlahBarang ?? this.jumlahBarang,
    );
  }

  @override
  String toString() {
    return 'KategoriBarang(id: $id, namaKategori: $namaKategori, kodeKategori: $kodeKategori, aktif: $aktif)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is KategoriBarang && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}