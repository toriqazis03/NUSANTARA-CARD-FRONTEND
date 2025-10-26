import 'barang.dart';

class BarangListResponse {
  final bool success;
  final String message;
  final List<Barang> data;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  BarangListResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory BarangListResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};
    final barangList = dataMap['data'] as List<dynamic>? ?? [];

    return BarangListResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: barangList.map((item) => Barang.fromJson(item as Map<String, dynamic>)).toList(),
      currentPage: _parseInt(dataMap['current_page']),
      perPage: _parseInt(dataMap['per_page']),
      total: _parseInt(dataMap['total']),
      lastPage: _parseInt(dataMap['last_page']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'data': data.map((item) => item.toJson()).toList(),
        'current_page': currentPage,
        'per_page': perPage,
        'total': total,
        'last_page': lastPage,
      },
    };
  }

  // Helper getters
  bool get hasNextPage => currentPage < lastPage;
  bool get hasPrevPage => currentPage > 1;
  int get totalPages => lastPage;
  bool get isEmpty => data.isEmpty;
  bool get isNotEmpty => data.isNotEmpty;

  // Safe parsing method
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  String toString() {
    return 'BarangListResponse(total: $total, currentPage: $currentPage, totalPages: $lastPage, items: ${data.length})';
  }
}