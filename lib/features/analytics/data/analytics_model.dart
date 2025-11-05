class AnalyticsActivity {
  final String aksi;
  final String deskripsi;
  final String user;
  final String waktu;

  AnalyticsActivity({
    required this.aksi,
    required this.deskripsi,
    required this.user,
    required this.waktu,
  });

  factory AnalyticsActivity.fromJson(Map<String, dynamic> json) {
    return AnalyticsActivity(
      aksi: json['aksi'] as String,
      deskripsi: json['deskripsi'] as String,
      user: json['user'] as String,
      waktu: json['waktu'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aksi': aksi,
      'deskripsi': deskripsi,
      'user': user,
      'waktu': waktu,
    };
  }
}

class AnalyticsTrend {
  final String bulan;
  final int totalBarang;
  final int totalOptimasi;

  AnalyticsTrend({
    required this.bulan,
    required this.totalBarang,
    required this.totalOptimasi,
  });

  factory AnalyticsTrend.fromJson(Map<String, dynamic> json) {
    return AnalyticsTrend(
      bulan: json['bulan'] as String,
      totalBarang: json['total_barang'] as int,
      totalOptimasi: json['total_optimasi'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bulan': bulan,
      'total_barang': totalBarang,
      'total_optimasi': totalOptimasi,
    };
  }
}

class AnalyticsDashboard {
  final int totalGudang;
  final int totalArea;
  final int totalBarang;
  final int totalPenempatan;
  final double kapasitasTerpakai;
  final int totalOptimasi;
  final int optimasiSukses;
  final double tingkatKeberhasilan;
  final List<AnalyticsActivity> aktivitasTerakhir;
  final List<AnalyticsTrend> trendBulanan;

  AnalyticsDashboard({
    required this.totalGudang,
    required this.totalArea,
    required this.totalBarang,
    required this.totalPenempatan,
    required this.kapasitasTerpakai,
    required this.totalOptimasi,
    required this.optimasiSukses,
    required this.tingkatKeberhasilan,
    required this.aktivitasTerakhir,
    required this.trendBulanan,
  });

  factory AnalyticsDashboard.fromJson(Map<String, dynamic> json) {
    return AnalyticsDashboard(
      totalGudang: json['total_gudang'] as int,
      totalArea: json['total_area'] as int,
      totalBarang: json['total_barang'] as int,
      totalPenempatan: json['total_penempatan'] as int,
      kapasitasTerpakai: (json['kapasitas_terpakai'] as num).toDouble(),
      totalOptimasi: json['total_optimasi'] as int,
      optimasiSukses: json['optimasi_sukses'] as int,
      tingkatKeberhasilan: (json['tingkat_keberhasilan'] as num).toDouble(),
      aktivitasTerakhir: (json['aktivitas_terakhir'] as List<dynamic>)
          .map((item) => AnalyticsActivity.fromJson(item as Map<String, dynamic>))
          .toList(),
      trendBulanan: (json['trend_bulanan'] as List<dynamic>)
          .map((item) => AnalyticsTrend.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_gudang': totalGudang,
      'total_area': totalArea,
      'total_barang': totalBarang,
      'total_penempatan': totalPenempatan,
      'kapasitas_terpakai': kapasitasTerpakai,
      'total_optimasi': totalOptimasi,
      'optimasi_sukses': optimasiSukses,
      'tingkat_keberhasilan': tingkatKeberhasilan,
      'aktivitas_terakhir': aktivitasTerakhir.map((item) => item.toJson()).toList(),
      'trend_bulanan': trendBulanan.map((item) => item.toJson()).toList(),
    };
  }

  // Dummy data for testing/fallback
  static AnalyticsDashboard createDummy() {
    return AnalyticsDashboard(
      totalGudang: 5,
      totalArea: 25,
      totalBarang: 150,
      totalPenempatan: 120,
      kapasitasTerpakai: 75.5,
      totalOptimasi: 10,
      optimasiSukses: 8,
      tingkatKeberhasilan: 80.0,
      aktivitasTerakhir: [
        AnalyticsActivity(
          aksi: 'create',
          deskripsi: 'Menambahkan barang baru',
          user: 'Admin User',
          waktu: '2 jam yang lalu',
        ),
        AnalyticsActivity(
          aksi: 'update',
          deskripsi: 'Memperbarui lokasi barang',
          user: 'Supervisor',
          waktu: '3 jam yang lalu',
        ),
        AnalyticsActivity(
          aksi: 'optimasi',
          deskripsi: 'Menjalankan optimasi penempatan',
          user: 'System',
          waktu: '5 jam yang lalu',
        ),
      ],
      trendBulanan: [
        AnalyticsTrend(bulan: '2024-09', totalBarang: 130, totalOptimasi: 5),
        AnalyticsTrend(bulan: '2024-10', totalBarang: 140, totalOptimasi: 7),
        AnalyticsTrend(bulan: '2024-11', totalBarang: 150, totalOptimasi: 10),
      ],
    );
  }
}

enum AnalyticsPeriod {
  today,
  week,
  month,
  year;

  String get value {
    switch (this) {
      case AnalyticsPeriod.today:
        return 'today';
      case AnalyticsPeriod.week:
        return 'week';
      case AnalyticsPeriod.month:
        return 'month';
      case AnalyticsPeriod.year:
        return 'year';
    }
  }

  String get displayName {
    switch (this) {
      case AnalyticsPeriod.today:
        return 'Hari Ini';
      case AnalyticsPeriod.week:
        return 'Minggu Ini';
      case AnalyticsPeriod.month:
        return 'Bulan Ini';
      case AnalyticsPeriod.year:
        return 'Tahun Ini';
    }
  }
}