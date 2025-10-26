import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import 'gudang_list_response.dart';
import 'gudang_request.dart';
import 'gudang_stats.dart';

class GudangService {
  final ApiClient _apiClient;

  GudangService(this._apiClient);

  Future<Either<Failure, GudangListResponse>> getGudang({
    int page = 1,
    int perPage = 10,
    String? search,
    int? status,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      if (status != null) {
        queryParameters['status'] = status.toString();
      }

      final response = await _apiClient.get(
        '/gudang',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final gudangListResponse = GudangListResponse.fromJson(response.data);
        return Right(gudangListResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get gudang',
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

  Future<Either<Failure, GudangResponse>> getGudangById(int id) async {
    try {
      final response = await _apiClient.get('/gudang/$id');

      if (response.statusCode == 200) {
        final gudangResponse = GudangResponse.fromJson(response.data);
        return Right(gudangResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get gudang',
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

  Future<Either<Failure, GudangResponse>> createGudang(CreateGudangRequest request) async {
    try {
      final response = await _apiClient.post(
        '/gudang',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final gudangResponse = GudangResponse.fromJson(response.data);
        return Right(gudangResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create gudang',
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

  Future<Either<Failure, GudangResponse>> updateGudang(
    int id,
    UpdateGudangRequest request,
  ) async {
    try {
      final response = await _apiClient.put(
        '/gudang/$id',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final gudangResponse = GudangResponse.fromJson(response.data);
        return Right(gudangResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to update gudang',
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

  Future<Either<Failure, bool>> deleteGudang(int id) async {
    try {
      final response = await _apiClient.delete('/gudang/$id');

      if (response.statusCode == 200) {
        return const Right(true);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete gudang',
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

  Future<Either<Failure, GudangResponse>> toggleGudangStatus(int id) async {
    try {
      final response = await _apiClient.patch('/gudang/$id/toggle-status');

      if (response.statusCode == 200) {
        final gudangResponse = GudangResponse.fromJson(response.data);
        return Right(gudangResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to toggle gudang status',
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

  Future<Either<Failure, GudangStatsResponse>> getGudangStats() async {
    try {
      final response = await _apiClient.get('/gudang/stats');

      if (response.statusCode == 200) {
        final statsResponse = GudangStatsResponse.fromJson(response.data);
        return Right(statsResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get gudang stats',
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