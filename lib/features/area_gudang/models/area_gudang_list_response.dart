import 'area_gudang_model.dart';

class AreaGudangListResponse {
  final List<AreaGudang> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? message;
  final bool success;

  AreaGudangListResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.message,
    required this.success,
  });

  factory AreaGudangListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    List<AreaGudang> areaGudangList = [];

    if (data != null) {
      // Handle paginated response (data.data array)
      if (data is Map && data['data'] is List) {
        areaGudangList = (data['data'] as List)
            .map((item) => AreaGudang.fromJson(item))
            .toList();
      }
      // Handle direct array response
      else if (data is List) {
        areaGudangList = data
            .map((item) => AreaGudang.fromJson(item))
            .toList();
      }
    }

    // Extract pagination info
    final paginationData = data is Map ? data : <String, dynamic>{};
    
    return AreaGudangListResponse(
      data: areaGudangList,
      currentPage: _parseInt(paginationData['current_page'] ?? 1),
      lastPage: _parseInt(paginationData['last_page'] ?? 1),
      perPage: _parseInt(paginationData['per_page'] ?? 10),
      total: _parseInt(paginationData['total'] ?? areaGudangList.length),
      message: json['message']?.toString(),
      success: _parseBool(json['success'] ?? true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'data': data.map((area) => area.toJson()).toList(),
        'current_page': currentPage,
        'last_page': lastPage,
        'per_page': perPage,
        'total': total,
      },
      'message': message,
      'success': success,
    };
  }

  // Helper methods
  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  bool get isEmpty => data.isEmpty;
  bool get isNotEmpty => data.isNotEmpty;

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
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
}