import 'package:dartz/dartz.dart';

import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import 'log_aktivitas_model.dart';

// Add NotFoundFailure class
class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message, super.code});
}

class LogAktivitasService {
  final ApiClient _apiClient;

  LogAktivitasService(this._apiClient);

  /// Get paginated list of log aktivitas with filtering
  Future<Either<Failure, LogAktivitasPaginatedResponse>> getLogAktivitas({
    LogAktivitasFilter? filter,
  }) async {
    try {
      final queryParams = filter?.toQueryParameters() ?? {'page': 1, 'per_page': 15};
      
      final response = await _apiClient.get(
        '/log-aktivitas',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        final paginatedResponse = LogAktivitasPaginatedResponse.fromJson(
          responseData['data'] as Map<String, dynamic>,
        );
        return Right(paginatedResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get log aktivitas',
          code: response.statusCode,
        ));
      }
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get detail of specific log aktivitas by ID
  Future<Either<Failure, LogAktivitas>> getLogAktivitasDetail(int id) async {
    try {
      final response = await _apiClient.get('/log-aktivitas/$id');

      if (response.statusCode == 200) {
        final responseData = response.data;
        final logAktivitas = LogAktivitas.fromJson(
          responseData['data'] as Map<String, dynamic>,
        );
        return Right(logAktivitas);
      } else if (response.statusCode == 404) {
        return Left(NotFoundFailure(
          message: response.data['message'] ?? 'Log aktivitas tidak ditemukan',
          code: response.statusCode,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get log aktivitas detail',
          code: response.statusCode,
        ));
      }
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Create new log aktivitas
  Future<Either<Failure, LogAktivitas>> createLogAktivitas(
    CreateLogAktivitasRequest request,
  ) async {
    try {
      final response = await _apiClient.post(
        '/log-aktivitas',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final responseData = response.data;
        final logAktivitas = LogAktivitas.fromJson(
          responseData['data'] as Map<String, dynamic>,
        );
        return Right(logAktivitas);
      } else if (response.statusCode == 422) {
        return Left(ValidationFailure(
          message: response.data['message'] ?? 'Validasi gagal',
          code: response.statusCode,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create log aktivitas',
          code: response.statusCode,
        ));
      }
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get available aksi types for filtering
  Future<Either<Failure, List<String>>> getAksiTypes() async {
    try {
      // This would typically come from an endpoint, but for now we'll return common types
      const aksiTypes = [
        'create',
        'update',
        'delete',
        'login',
        'logout',
        'view',
        'export',
        'import',
        'restore',
        'optimize',
      ];
      
      return const Right(aksiTypes);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Get available model types for filtering  
  Future<Either<Failure, List<String>>> getModelTypes() async {
    try {
      // This would typically come from an endpoint, but for now we'll return common types
      const modelTypes = [
        'App\\Models\\Barang',
        'App\\Models\\Gudang',
        'App\\Models\\AreaGudang',
        'App\\Models\\KategoriBarang',
        'App\\Models\\User',
        'App\\Models\\PenempatanBarang',
      ];
      
      return const Right(modelTypes);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}