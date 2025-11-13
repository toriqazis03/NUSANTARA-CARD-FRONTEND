import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class LogAktivitas extends Equatable {
  final int id;
  final String aksi;
  final String deskripsi;
  final String? modelType;
  final int? modelId;
  final Map<String, dynamic>? dataLama;
  final Map<String, dynamic>? dataBaru;
  final int userId;
  final LogAktivitasUser? user;
  final DateTime tanggal;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LogAktivitas({
    required this.id,
    required this.aksi,
    required this.deskripsi,
    this.modelType,
    this.modelId,
    this.dataLama,
    this.dataBaru,
    required this.userId,
    this.user,
    required this.tanggal,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LogAktivitas.fromJson(Map<String, dynamic> json) {
    // Parse model_id safely - could be int or string or null
    int? parsedModelId;
    if (json['model_id'] != null) {
      if (json['model_id'] is int) {
        parsedModelId = json['model_id'] as int;
      } else if (json['model_id'] is String) {
        parsedModelId = int.tryParse(json['model_id'] as String);
      }
    }

    // Parse tanggal/waktu - API returns format "dd/MM/yyyy HH:mm:ss"
    DateTime parsedTanggal;
    try {
      final waktuStr = json['waktu'] ?? json['tanggal'];
      if (waktuStr != null) {
        // Try to parse custom format: "13/11/2025 09:59:58"
        final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
        parsedTanggal = dateFormat.parse(waktuStr as String);
      } else {
        parsedTanggal = DateTime.now();
      }
    } catch (e) {
      // Fallback to created_at if waktu/tanggal parsing fails
      parsedTanggal = DateTime.parse(json['created_at'] as String);
    }

    return LogAktivitas(
      id: json['id'] as int,
      aksi: json['aksi'] as String,
      deskripsi: json['deskripsi'] as String,
      modelType: json['model_type'] != null ? json['model_type'] as String : null,
      modelId: parsedModelId,
      dataLama: json['data_lama'] != null ? json['data_lama'] as Map<String, dynamic> : null,
      dataBaru: json['data_baru'] != null ? json['data_baru'] as Map<String, dynamic> : null,
      userId: json['user_id'] != null ? json['user_id'] as int : (json['user'] != null ? json['user']['id'] as int : 0),
      user: json['user'] != null
          ? LogAktivitasUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      tanggal: parsedTanggal,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'aksi': aksi,
      'deskripsi': deskripsi,
      'model_type': modelType,
      'model_id': modelId,
      'data_lama': dataLama,
      'data_baru': dataBaru,
      'user_id': userId,
      'user': user?.toJson(),
      'tanggal': tanggal.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        aksi,
        deskripsi,
        modelType,
        modelId,
        dataLama,
        dataBaru,
        userId,
        user,
        tanggal,
        createdAt,
        updatedAt,
      ];
}

class LogAktivitasUser extends Equatable {
  final int id;
  final String? name;
  final String email;
  final String? role;

  const LogAktivitasUser({
    required this.id,
    this.name,
    required this.email,
    this.role,
  });

  factory LogAktivitasUser.fromJson(Map<String, dynamic> json) {
    return LogAktivitasUser(
      id: json['id'] as int,
      name: json['name'] != null ? json['name'] as String : null,
      email: json['email'] as String,
      role: json['role'] != null ? json['role'] as String : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
    };
  }

  @override
  List<Object?> get props => [id, name, email, role];
}

class LogAktivitasPaginatedResponse extends Equatable {
  final int currentPage;
  final List<LogAktivitas> data;
  final String? firstPageUrl;
  final int? from;
  final int lastPage;
  final String? lastPageUrl;
  final String? nextPageUrl;
  final String path;
  final int perPage;
  final String? prevPageUrl;
  final int? to;
  final int total;

  const LogAktivitasPaginatedResponse({
    required this.currentPage,
    required this.data,
    this.firstPageUrl,
    this.from,
    required this.lastPage,
    this.lastPageUrl,
    this.nextPageUrl,
    required this.path,
    required this.perPage,
    this.prevPageUrl,
    this.to,
    required this.total,
  });

  factory LogAktivitasPaginatedResponse.fromJson(Map<String, dynamic> json) {
    return LogAktivitasPaginatedResponse(
      currentPage: json['current_page'] as int,
      data: (json['data'] as List)
          .map((item) => LogAktivitas.fromJson(item as Map<String, dynamic>))
          .toList(),
      firstPageUrl: json['first_page_url'] != null ? json['first_page_url'] as String : null,
      from: json['from'] != null ? json['from'] as int : null,
      lastPage: json['last_page'] as int,
      lastPageUrl: json['last_page_url'] != null ? json['last_page_url'] as String : null,
      nextPageUrl: json['next_page_url'] != null ? json['next_page_url'] as String : null,
      path: json['path'] as String,
      perPage: json['per_page'] as int,
      prevPageUrl: json['prev_page_url'] != null ? json['prev_page_url'] as String : null,
      to: json['to'] != null ? json['to'] as int : null,
      total: json['total'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': data.map((item) => item.toJson()).toList(),
      'first_page_url': firstPageUrl,
      'from': from,
      'last_page': lastPage,
      'last_page_url': lastPageUrl,
      'next_page_url': nextPageUrl,
      'path': path,
      'per_page': perPage,
      'prev_page_url': prevPageUrl,
      'to': to,
      'total': total,
    };
  }

  @override
  List<Object?> get props => [
        currentPage,
        data,
        firstPageUrl,
        from,
        lastPage,
        lastPageUrl,
        nextPageUrl,
        path,
        perPage,
        prevPageUrl,
        to,
        total,
      ];
}

class CreateLogAktivitasRequest extends Equatable {
  final String aksi;
  final String deskripsi;
  final String? modelType;
  final int? modelId;
  final Map<String, dynamic>? dataLama;
  final Map<String, dynamic>? dataBaru;

  const CreateLogAktivitasRequest({
    required this.aksi,
    required this.deskripsi,
    this.modelType,
    this.modelId,
    this.dataLama,
    this.dataBaru,
  });

  Map<String, dynamic> toJson() {
    return {
      'aksi': aksi,
      'deskripsi': deskripsi,
      'model_type': modelType,
      'model_id': modelId,
      'data_lama': dataLama,
      'data_baru': dataBaru,
    };
  }

  @override
  List<Object?> get props => [
        aksi,
        deskripsi,
        modelType,
        modelId,
        dataLama,
        dataBaru,
      ];
}

class LogAktivitasFilter extends Equatable {
  final int page;
  final int perPage;
  final String? search;
  final String? aksi;
  final int? userId;
  final String? startDate;
  final String? endDate;
  final String? modelType;

  const LogAktivitasFilter({
    this.page = 1,
    this.perPage = 15,
    this.search,
    this.aksi,
    this.userId,
    this.startDate,
    this.endDate,
    this.modelType,
  });

  Map<String, dynamic> toQueryParameters() {
    final Map<String, dynamic> params = {
      'page': page,
      'per_page': perPage,
    };

    if (search != null && search!.isNotEmpty) {
      params['search'] = search;
    }
    if (aksi != null && aksi!.isNotEmpty) {
      params['aksi'] = aksi;
    }
    if (userId != null) {
      params['user_id'] = userId;
    }
    if (startDate != null && startDate!.isNotEmpty) {
      params['start_date'] = startDate;
    }
    if (endDate != null && endDate!.isNotEmpty) {
      params['end_date'] = endDate;
    }
    if (modelType != null && modelType!.isNotEmpty) {
      params['model_type'] = modelType;
    }

    return params;
  }

  LogAktivitasFilter copyWith({
    int? page,
    int? perPage,
    String? search,
    String? aksi,
    int? userId,
    String? startDate,
    String? endDate,
    String? modelType,
  }) {
    return LogAktivitasFilter(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      search: search ?? this.search,
      aksi: aksi ?? this.aksi,
      userId: userId ?? this.userId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      modelType: modelType ?? this.modelType,
    );
  }

  @override
  List<Object?> get props => [
        page,
        perPage,
        search,
        aksi,
        userId,
        startDate,
        endDate,
        modelType,
      ];
}