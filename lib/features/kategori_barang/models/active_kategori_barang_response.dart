class ActiveKategoriBarang {
  final int id;
  final String namaKategori;
  final String kodeKategori;

  ActiveKategoriBarang({
    required this.id,
    required this.namaKategori,
    required this.kodeKategori,
  });

  factory ActiveKategoriBarang.fromJson(Map<String, dynamic> json) {
    return ActiveKategoriBarang(
      id: _parseInt(json['id']),
      namaKategori: json['nama_kategori']?.toString() ?? '',
      kodeKategori: json['kode_kategori']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
      'kode_kategori': kodeKategori,
    };
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get displayName => '$kodeKategori - $namaKategori';

  @override
  String toString() {
    return 'ActiveKategoriBarang(id: $id, namaKategori: $namaKategori, kodeKategori: $kodeKategori)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ActiveKategoriBarang && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class ActiveKategoriBarangResponse {
  final bool success;
  final String message;
  final List<ActiveKategoriBarang> data;

  ActiveKategoriBarangResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ActiveKategoriBarangResponse.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>? ?? [];

    return ActiveKategoriBarangResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: dataList
          .map((item) => ActiveKategoriBarang.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }

  // Helper methods
  bool get isEmpty => data.isEmpty;
  bool get isNotEmpty => data.isNotEmpty;
  int get length => data.length;

  @override
  String toString() {
    return 'ActiveKategoriBarangResponse(success: $success, data: ${data.length} items)';
  }
}