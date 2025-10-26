class KategoriTerpopuler {
  final int id;
  final String namaKategori;
  final String? kodeKategori;
  final int jumlahBarang;

  KategoriTerpopuler({
    required this.id,
    required this.namaKategori,
    this.kodeKategori,
    required this.jumlahBarang,
  });

  factory KategoriTerpopuler.fromJson(Map<String, dynamic> json) {
    return KategoriTerpopuler(
      id: _parseInt(json['id']),
      namaKategori: json['nama_kategori']?.toString() ?? '',
      kodeKategori: json['kode_kategori']?.toString(),
      jumlahBarang: _parseInt(json['jumlah_barang']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
      if (kodeKategori != null) 'kode_kategori': kodeKategori,
      'jumlah_barang': jumlahBarang,
    };
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  String toString() {
    return 'KategoriTerpopuler(id: $id, namaKategori: $namaKategori, kodeKategori: $kodeKategori, jumlahBarang: $jumlahBarang)';
  }
}

class KategoriBarangStatsResponse {
  final bool success;
  final String message;
  final int totalKategori;
  final int kategoriAktif;
  final int kategoriNonaktif;
  final int totalBarangPerKategori;
  final List<KategoriTerpopuler> kategoriTerpopuler;

  KategoriBarangStatsResponse({
    required this.success,
    required this.message,
    required this.totalKategori,
    required this.kategoriAktif,
    required this.kategoriNonaktif,
    required this.totalBarangPerKategori,
    required this.kategoriTerpopuler,
  });

  factory KategoriBarangStatsResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};
    final kategoriTerpopulerList = dataMap['kategori_terpopuler'] as List<dynamic>? ?? [];

    return KategoriBarangStatsResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      totalKategori: _parseInt(dataMap['total_kategori']),
      kategoriAktif: _parseInt(dataMap['kategori_aktif']),
      kategoriNonaktif: _parseInt(dataMap['kategori_nonaktif']),
      totalBarangPerKategori: _parseInt(dataMap['total_barang_per_kategori']),
      kategoriTerpopuler: kategoriTerpopulerList
          .map((item) => KategoriTerpopuler.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'total_kategori': totalKategori,
        'kategori_aktif': kategoriAktif,
        'kategori_nonaktif': kategoriNonaktif,
        'total_barang_per_kategori': totalBarangPerKategori,
        'kategori_terpopuler': kategoriTerpopuler.map((item) => item.toJson()).toList(),
      },
    };
  }

  // Safe parsing method
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // Helper methods
  double get persentaseAktif {
    if (totalKategori == 0) return 0.0;
    return (kategoriAktif / totalKategori) * 100;
  }

  double get persentaseNonaktif {
    if (totalKategori == 0) return 0.0;
    return (kategoriNonaktif / totalKategori) * 100;
  }

  double get rataRataBarangPerKategori {
    if (kategoriAktif == 0) return 0.0;
    return totalBarangPerKategori / kategoriAktif;
  }

  bool get hasKategoriTerpopuler => kategoriTerpopuler.isNotEmpty;

  @override
  String toString() {
    return 'KategoriBarangStatsResponse(totalKategori: $totalKategori, kategoriAktif: $kategoriAktif, kategoriNonaktif: $kategoriNonaktif)';
  }
}