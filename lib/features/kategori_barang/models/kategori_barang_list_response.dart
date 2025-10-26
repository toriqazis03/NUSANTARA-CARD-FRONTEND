import 'kategori_barang.dart';

class KategoriBarangListResponse {
  final bool success;
  final String message;
  final List<KategoriBarang> data;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final int from;
  final int to;

  KategoriBarangListResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
    required this.from,
    required this.to,
  });

  factory KategoriBarangListResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};
    final dataList = dataMap['data'] as List<dynamic>? ?? [];

    return KategoriBarangListResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: dataList
          .map((item) => KategoriBarang.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: _parseInt(dataMap['current_page']),
      perPage: _parseInt(dataMap['per_page']),
      total: _parseInt(dataMap['total']),
      lastPage: _parseInt(dataMap['last_page']),
      from: _parseInt(dataMap['from']),
      to: _parseInt(dataMap['to']),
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
        'from': from,
        'to': to,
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
  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  bool get isEmpty => data.isEmpty;
  bool get isNotEmpty => data.isNotEmpty;
  int get length => data.length;

  @override
  String toString() {
    return 'KategoriBarangListResponse(success: $success, data: ${data.length} items, currentPage: $currentPage/$lastPage)';
  }
}