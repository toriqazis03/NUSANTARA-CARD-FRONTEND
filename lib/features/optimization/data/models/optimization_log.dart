import 'dart:convert';

class OptimizationLog {
  final int id;
  final String algoritma;
  final String status;
  final String waktuMulai;
  final String? waktuSelesai;
  final int estimasiWaktu;
  final String targetOptimasi;
  final OptimizationParameters parameterOptimasi;
  final double? progressPercentage;
  final int recommendationsCount;
  final bool dapatDibatalkan;

  OptimizationLog({
    required this.id,
    required this.algoritma,
    required this.status,
    required this.waktuMulai,
    this.waktuSelesai,
    required this.estimasiWaktu,
    required this.targetOptimasi,
    required this.parameterOptimasi,
    this.progressPercentage,
    required this.recommendationsCount,
    required this.dapatDibatalkan,
  });

  factory OptimizationLog.fromJson(Map<String, dynamic> json) {
    // Parse parameter_optimasi yang mungkin berupa string JSON
    Map<String, dynamic> parameterData = {};
    if (json['parameter_optimasi'] != null) {
      if (json['parameter_optimasi'] is String) {
        try {
          parameterData = jsonDecode(json['parameter_optimasi']);
        } catch (e) {
          print('Error parsing parameter_optimasi: $e');
          parameterData = {};
        }
      } else if (json['parameter_optimasi'] is Map<String, dynamic>) {
        parameterData = json['parameter_optimasi'];
      }
    }

    return OptimizationLog(
      id: json['log_optimasi_id'] ?? json['id'],
      algoritma: json['algoritma'] ?? '',
      status: json['status'] ?? '',
      waktuMulai: json['waktu_mulai'] ?? '',
      waktuSelesai: json['waktu_selesai'],
      estimasiWaktu: json['estimasi_waktu'] ?? 0,
      targetOptimasi: json['target_optimasi'] ?? '',
      parameterOptimasi: OptimizationParameters.fromJson(parameterData),
      progressPercentage: _parseToDouble(json['progress_percentage']),
      recommendationsCount: json['recommendations_count'] ?? json['total_rekomendasi'] ?? 0,
      dapatDibatalkan: json['dapat_dibatalkan'] ?? false,
    );
  }

  static double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'log_optimasi_id': id,
      'algoritma': algoritma,
      'status': status,
      'waktu_mulai': waktuMulai,
      'waktu_selesai': waktuSelesai,
      'estimasi_waktu': estimasiWaktu,
      'target_optimasi': targetOptimasi,
      'parameter_optimasi': parameterOptimasi.toJson(),
      'progress_percentage': progressPercentage,
      'recommendations_count': recommendationsCount,
      'dapat_dibatalkan': dapatDibatalkan,
    };
  }
}

class OptimizationParameters {
  final double temperatureInitial;
  final double? temperatureFinal;
  final double coolingRate;
  final int maxIterations;

  OptimizationParameters({
    required this.temperatureInitial,
    this.temperatureFinal,
    required this.coolingRate,
    required this.maxIterations,
  });

  factory OptimizationParameters.fromJson(Map<String, dynamic> json) {
    return OptimizationParameters(
      temperatureInitial: _parseToDouble(json['temperature_initial'] ?? json['algorithm_params']?['temperature_initial']) ?? 1000.0,
      temperatureFinal: _parseToDouble(json['temperature_final'] ?? json['algorithm_params']?['temperature_final']),
      coolingRate: _parseToDouble(json['cooling_rate'] ?? json['algorithm_params']?['cooling_rate']) ?? 0.95,
      maxIterations: json['max_iterations'] ?? json['algorithm_params']?['max_iterations'] ?? 1000,
    );
  }

  static double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature_initial': temperatureInitial,
      'temperature_final': temperatureFinal,
      'cooling_rate': coolingRate,
      'max_iterations': maxIterations,
    };
  }
}