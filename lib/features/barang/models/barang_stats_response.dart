class BarangByKategori {
  final int kategoriId;
  final String namaKategori;
  final int jumlah;

  BarangByKategori({
    required this.kategoriId,
    required this.namaKategori,
    required this.jumlah,
  });

  factory BarangByKategori.fromJson(Map<String, dynamic> json) {
    return BarangByKategori(
      kategoriId: _parseInt(json['kategori_id']),
      namaKategori: json['nama_kategori']?.toString() ?? '',
      jumlah: _parseInt(json['jumlah']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kategori_id': kategoriId,
      'nama_kategori': namaKategori,
      'jumlah': jumlah,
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
    return 'BarangByKategori(kategoriId: $kategoriId, namaKategori: $namaKategori, jumlah: $jumlah)';
  }
}

class BarangByPrioritas {
  final String prioritas;
  final int jumlah;

  BarangByPrioritas({
    required this.prioritas,
    required this.jumlah,
  });

  factory BarangByPrioritas.fromJson(Map<String, dynamic> json) {
    return BarangByPrioritas(
      prioritas: json['prioritas']?.toString() ?? '',
      jumlah: _parseInt(json['jumlah']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prioritas': prioritas,
      'jumlah': jumlah,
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
    return 'BarangByPrioritas(prioritas: $prioritas, jumlah: $jumlah)';
  }
}

class BarangStatsResponse {
  final bool success;
  final String message;
  final int totalBarang;
  final int barangAktif;
  final int barangNonaktif;
  final int barangMudahPecah;
  final double totalVolume;
  final List<BarangByKategori> byKategori;
  final List<BarangByPrioritas> byPrioritas;

  BarangStatsResponse({
    required this.success,
    required this.message,
    required this.totalBarang,
    required this.barangAktif,
    required this.barangNonaktif,
    required this.barangMudahPecah,
    required this.totalVolume,
    required this.byKategori,
    required this.byPrioritas,
  });

  factory BarangStatsResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};
    final byKategoriList = dataMap['by_kategori'] as List<dynamic>? ?? [];
    final byPrioritasList = dataMap['by_prioritas'] as List<dynamic>? ?? [];

    return BarangStatsResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      totalBarang: _parseInt(dataMap['total_barang']),
      barangAktif: _parseInt(dataMap['barang_aktif']),
      barangNonaktif: _parseInt(dataMap['barang_nonaktif']),
      barangMudahPecah: _parseInt(dataMap['barang_mudah_pecah']),
      totalVolume: _parseDouble(dataMap['total_volume']),
      byKategori: byKategoriList
          .map((item) => BarangByKategori.fromJson(item as Map<String, dynamic>))
          .toList(),
      byPrioritas: byPrioritasList
          .map((item) => BarangByPrioritas.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'total_barang': totalBarang,
        'barang_aktif': barangAktif,
        'barang_nonaktif': barangNonaktif,
        'barang_mudah_pecah': barangMudahPecah,
        'total_volume': totalVolume,
        'by_kategori': byKategori.map((item) => item.toJson()).toList(),
        'by_prioritas': byPrioritas.map((item) => item.toJson()).toList(),
      },
    };
  }

  // Safe parsing methods
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper methods
  double get persentaseAktif {
    if (totalBarang == 0) return 0.0;
    return (barangAktif / totalBarang) * 100;
  }

  double get persentaseNonaktif {
    if (totalBarang == 0) return 0.0;
    return (barangNonaktif / totalBarang) * 100;
  }

  double get persentaseMudahPecah {
    if (totalBarang == 0) return 0.0;
    return (barangMudahPecah / totalBarang) * 100;
  }

  double get rataRataVolume {
    if (totalBarang == 0) return 0.0;
    return totalVolume / totalBarang;
  }

  bool get hasByKategori => byKategori.isNotEmpty;
  bool get hasByPrioritas => byPrioritas.isNotEmpty;

  @override
  String toString() {
    return 'BarangStatsResponse(totalBarang: $totalBarang, barangAktif: $barangAktif, barangNonaktif: $barangNonaktif)';
  }
}