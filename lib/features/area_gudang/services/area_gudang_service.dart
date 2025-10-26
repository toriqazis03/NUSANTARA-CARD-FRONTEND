import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../models/models.dart';

class AreaGudangService {
  final ApiClient _apiClient;

  AreaGudangService(this._apiClient);

  // GET /api/area-gudang - Get area gudang dengan pagination dan filtering
  Future<Either<Failure, AreaGudangListResponse>> getAreaGudang({
    int page = 1,
    int perPage = 10,
    String? search,
    String? gudangId,
    String? jenisArea, // rak, lantai, khusus
    bool? tersedia,
    String? sortBy,
    String? sortOrder = 'asc', // asc atau desc
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (gudangId != null && gudangId.isNotEmpty) {
        queryParams['gudang_id'] = gudangId;
      }
      if (jenisArea != null && jenisArea.isNotEmpty) {
        queryParams['jenis_area'] = jenisArea;
      }
      if (tersedia != null) {
        queryParams['tersedia'] = tersedia ? '1' : '0';
      }
      if (sortBy != null && sortBy.isNotEmpty) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParams['sort_order'] = sortOrder;
      }

      final response = await _apiClient.get(
        '/area-gudang',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final areaGudangListResponse = AreaGudangListResponse.fromJson(response.data);
        return Right(areaGudangListResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get area gudang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // GET /api/area-gudang/stats - Get statistik area gudang
  Future<Either<Failure, AreaGudangStatsResponse>> getAreaGudangStats({
    String? gudangId,
    String? jenisArea,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (gudangId != null && gudangId.isNotEmpty) {
        queryParams['gudang_id'] = gudangId;
      }
      if (jenisArea != null && jenisArea.isNotEmpty) {
        queryParams['jenis_area'] = jenisArea;
      }

      final response = await _apiClient.get(
        '/area-gudang/stats',
        queryParameters: queryParams.isNotEmpty ? queryParams : {},
      );

      if (response.statusCode == 200) {
        final areaGudangStatsResponse = AreaGudangStatsResponse.fromJson(response.data);
        return Right(areaGudangStatsResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get area gudang stats',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // GET /api/area-gudang/{id} - Get area gudang by ID
  Future<Either<Failure, AreaGudang>> getAreaGudangById(String id) async {
    try {
      final response = await _apiClient.get('/area-gudang/$id');

      if (response.statusCode == 200) {
        final areaGudang = AreaGudang.fromJson(response.data['data']);
        return Right(areaGudang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Area gudang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get area gudang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // POST /api/area-gudang - Create new area gudang
  Future<Either<Failure, AreaGudang>> createAreaGudang(CreateAreaGudangRequest request) async {
    try {
      final response = await _apiClient.post(
        '/area-gudang',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final areaGudang = AreaGudang.fromJson(response.data['data']);
        return Right(areaGudang);
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>? ?? {};
        final errorMessages = errors.values.expand((e) => e as List).join(', ');
        return Left(ValidationFailure(
          message: 'Validation error: $errorMessages',
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create area gudang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // PUT /api/area-gudang/{id} - Update area gudang
  Future<Either<Failure, AreaGudang>> updateAreaGudang(String id, UpdateAreaGudangRequest request) async {
    try {
      final response = await _apiClient.put(
        '/area-gudang/$id',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final areaGudang = AreaGudang.fromJson(response.data['data']);
        return Right(areaGudang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Area gudang tidak ditemukan',
          code: 404,
        ));
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>? ?? {};
        final errorMessages = errors.values.expand((e) => e as List).join(', ');
        return Left(ValidationFailure(
          message: 'Validation error: $errorMessages',
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to update area gudang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // DELETE /api/area-gudang/{id} - Delete area gudang
  Future<Either<Failure, bool>> deleteAreaGudang(String id) async {
    try {
      final response = await _apiClient.delete('/area-gudang/$id');

      if (response.statusCode == 200) {
        return const Right(true);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Area gudang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete area gudang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // PATCH /api/area-gudang/{id}/toggle-status - Toggle status area gudang
  Future<Either<Failure, AreaGudang>> toggleAreaGudangStatus(String id) async {
    try {
      final response = await _apiClient.patch('/area-gudang/$id/toggle-status');

      if (response.statusCode == 200) {
        final areaGudang = AreaGudang.fromJson(response.data['data']);
        return Right(areaGudang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Area gudang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to toggle area gudang status',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }
}