import 'package:equatable/equatable.dart';

class GudangStatsResponse extends Equatable {
  final bool success;
  final String message;
  final GudangStatsData data;

  const GudangStatsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory GudangStatsResponse.fromJson(Map<String, dynamic> json) {
    return GudangStatsResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: GudangStatsData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }

  @override
  List<Object?> get props => [success, message, data];
}

class GudangStatsData extends Equatable {
  final int totalGudang;
  final int gudangAktif;
  final int gudangTidakAktif;
  final double totalKapasitas;
  final double kapasitasTerpakai;
  final double persentasePenggunaan;

  const GudangStatsData({
    required this.totalGudang,
    required this.gudangAktif,
    required this.gudangTidakAktif,
    required this.totalKapasitas,
    required this.kapasitasTerpakai,
    required this.persentasePenggunaan,
  });

  factory GudangStatsData.fromJson(Map<String, dynamic> json) {
    return GudangStatsData(
      totalGudang: _parseInt(json['total_gudang']),
      gudangAktif: _parseInt(json['gudang_aktif']),
      gudangTidakAktif: _parseInt(json['gudang_tidak_aktif']),
      totalKapasitas: _parseDouble(json['total_kapasitas']),
      kapasitasTerpakai: _parseDouble(json['kapasitas_terpakai']),
      persentasePenggunaan: _parseDouble(json['persentase_penggunaan']),
    );
  }

  // Helper methods untuk parsing yang aman
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'total_gudang': totalGudang,
      'gudang_aktif': gudangAktif,
      'gudang_tidak_aktif': gudangTidakAktif,
      'total_kapasitas': totalKapasitas,
      'kapasitas_terpakai': kapasitasTerpakai,
      'persentase_penggunaan': persentasePenggunaan,
    };
  }

  // Helper method untuk kapasitas tersisa
  double get kapasitasTersisa => totalKapasitas - kapasitasTerpakai;

  // Helper method untuk format persentase
  String get persentaseText => '${persentasePenggunaan.toStringAsFixed(1)}%';

  @override
  List<Object?> get props => [
        totalGudang,
        gudangAktif,
        gudangTidakAktif,
        totalKapasitas,
        kapasitasTerpakai,
        persentasePenggunaan,
      ];
}