import 'package:equatable/equatable.dart';

import 'gudang_model.dart';

class GudangListResponse extends Equatable {
  final bool success;
  final String message;
  final GudangListData data;

  const GudangListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory GudangListResponse.fromJson(Map<String, dynamic> json) {
    return GudangListResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: GudangListData.fromJson(json['data'] as Map<String, dynamic>),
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

class GudangListData extends Equatable {
  final List<Gudang> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const GudangListData({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory GudangListData.fromJson(Map<String, dynamic> json) {
    return GudangListData(
      data: (json['data'] as List<dynamic>)
          .map((item) => Gudang.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int,
      lastPage: json['last_page'] as int,
      perPage: json['per_page'] as int,
      total: json['total'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((gudang) => gudang.toJson()).toList(),
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
    };
  }

  @override
  List<Object?> get props => [data, currentPage, lastPage, perPage, total];
}

class GudangResponse extends Equatable {
  final bool success;
  final String message;
  final Gudang data;

  const GudangResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory GudangResponse.fromJson(Map<String, dynamic> json) {
    return GudangResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: Gudang.fromJson(json['data'] as Map<String, dynamic>),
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