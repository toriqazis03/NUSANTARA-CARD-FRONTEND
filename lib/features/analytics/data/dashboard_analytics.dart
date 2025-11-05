import 'package:json_annotation/json_annotation.dart';

part 'dashboard_analytics.g.dart';

@JsonSerializable()
class DashboardAnalytics {
  @JsonKey(name: 'total_gudang')
  final int totalGudang;
  
  @JsonKey(name: 'total_area')
  final int totalArea;
  
  @JsonKey(name: 'total_barang')
  final int totalBarang;
  
  @JsonKey(name: 'total_penempatan')
  final int totalPenempatan;
  
  @JsonKey(name: 'kapasitas_terpakai')
  final double kapasitasTerpakai;
  
  @JsonKey(name: 'total_optimasi')
  final int totalOptimasi;
  
  @JsonKey(name: 'optimasi_sukses')
  final int optimasiSukses;
  
  @JsonKey(name: 'tingkat_keberhasilan')
  final double tingkatKeberhasilan;
  
  @JsonKey(name: 'aktivitas_terakhir')
  final List<RecentActivity> aktivitasTerakhir;
  
  @JsonKey(name: 'trend_bulanan')
  final List<MonthlyTrend> trendBulanan;

  const DashboardAnalytics({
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

  factory DashboardAnalytics.fromJson(Map<String, dynamic> json) =>
      _$DashboardAnalyticsFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardAnalyticsToJson(this);
}

@JsonSerializable()
class RecentActivity {
  final String aksi;
  final String deskripsi;
  final String user;
  final String waktu;

  const RecentActivity({
    required this.aksi,
    required this.deskripsi,
    required this.user,
    required this.waktu,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) =>
      _$RecentActivityFromJson(json);

  Map<String, dynamic> toJson() => _$RecentActivityToJson(this);
}

@JsonSerializable()
class MonthlyTrend {
  final String bulan;
  
  @JsonKey(name: 'total_barang')
  final int totalBarang;
  
  @JsonKey(name: 'total_optimasi')
  final int totalOptimasi;

  const MonthlyTrend({
    required this.bulan,
    required this.totalBarang,
    required this.totalOptimasi,
  });

  factory MonthlyTrend.fromJson(Map<String, dynamic> json) =>
      _$MonthlyTrendFromJson(json);

  Map<String, dynamic> toJson() => _$MonthlyTrendToJson(this);
}

@JsonSerializable()
class DashboardAnalyticsResponse {
  final bool success;
  final String message;
  final DashboardAnalytics data;

  const DashboardAnalyticsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DashboardAnalyticsResponse.fromJson(Map<String, dynamic> json) =>
      _$DashboardAnalyticsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardAnalyticsResponseToJson(this);
}