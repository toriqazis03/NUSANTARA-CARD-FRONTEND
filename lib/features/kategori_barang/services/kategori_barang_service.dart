import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../models/models.dart';

class KategoriBarangService {
  final ApiClient _apiClient;

  KategoriBarangService(this._apiClient);

  // GET /api/kategori-barang - Get list kategori barang dengan pagination dan filter
  Future<Either<Failure, KategoriBarangListResponse>> getKategoriBarang({
    int page = 1,
    int perPage = 10,
    String? search,
    bool? aktif,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      if (aktif != null) {
        queryParams['aktif'] = aktif ? '1' : '0';
      }

      final response = await _apiClient.get(
        '/kategori-barang',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final kategoriBarangListResponse = KategoriBarangListResponse.fromJson(response.data);
        return Right(kategoriBarangListResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get kategori barang',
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

  // GET /api/kategori-barang/stats - Get kategori barang statistics
  Future<Either<Failure, KategoriBarangStatsResponse>> getKategoriBarangStats() async {
    try {
      final response = await _apiClient.get('/kategori-barang/stats');

      if (response.statusCode == 200) {
        final kategoriBarangStatsResponse = KategoriBarangStatsResponse.fromJson(response.data);
        return Right(kategoriBarangStatsResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get kategori barang stats',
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

  // GET /api/kategori-barang/aktif - Get active kategori barang for dropdown
  Future<Either<Failure, ActiveKategoriBarangResponse>> getActiveKategoriBarang() async {
    try {
      final response = await _apiClient.get('/kategori-barang/aktif');

      if (response.statusCode == 200) {
        final activeKategoriBarangResponse = ActiveKategoriBarangResponse.fromJson(response.data);
        return Right(activeKategoriBarangResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get active kategori barang',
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

  // GET /api/kategori-barang/{id} - Get kategori barang by ID
  Future<Either<Failure, KategoriBarang>> getKategoriBarangById(String id) async {
    try {
      final response = await _apiClient.get('/kategori-barang/$id');

      if (response.statusCode == 200) {
        final kategoriBarang = KategoriBarang.fromJson(response.data['data']);
        return Right(kategoriBarang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Kategori barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get kategori barang',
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

  // POST /api/kategori-barang - Create new kategori barang
  Future<Either<Failure, KategoriBarang>> createKategoriBarang(CreateKategoriBarangRequest request) async {
    try {
      if (!request.isValid) {
        return Left(ValidationFailure(
          message: 'Data tidak valid: ${request.validate().join(', ')}',
        ));
      }

      final response = await _apiClient.post(
        '/kategori-barang',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final kategoriBarang = KategoriBarang.fromJson(response.data['data']);
        return Right(kategoriBarang);
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>? ?? {};
        final errorMessages = errors.values.expand((e) => e as List).join(', ');
        return Left(ValidationFailure(
          message: 'Validation error: $errorMessages',
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create kategori barang',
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

  // PUT /api/kategori-barang/{id} - Update kategori barang
  Future<Either<Failure, KategoriBarang>> updateKategoriBarang(String id, UpdateKategoriBarangRequest request) async {
    try {
      if (!request.isValid) {
        return Left(ValidationFailure(
          message: 'Data tidak valid: ${request.validate().join(', ')}',
        ));
      }

      if (!request.hasData) {
        return Left(ValidationFailure(
          message: 'Tidak ada data yang diupdate',
        ));
      }

      final response = await _apiClient.put(
        '/kategori-barang/$id',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final kategoriBarang = KategoriBarang.fromJson(response.data['data']);
        return Right(kategoriBarang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Kategori barang tidak ditemukan',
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
          message: response.data['message'] ?? 'Failed to update kategori barang',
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

  // DELETE /api/kategori-barang/{id} - Delete kategori barang
  Future<Either<Failure, bool>> deleteKategoriBarang(String id) async {
    try {
      final response = await _apiClient.delete('/kategori-barang/$id');

      if (response.statusCode == 200) {
        return const Right(true);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Kategori barang tidak ditemukan',
          code: 404,
        ));
      } else if (response.statusCode == 409) {
        return Left(ServerFailure(
          message: 'Kategori barang masih digunakan dan tidak dapat dihapus',
          code: 409,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete kategori barang',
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

  // PATCH /api/kategori-barang/{id}/toggle-status - Toggle status aktif kategori barang
  Future<Either<Failure, KategoriBarang>> toggleKategoriBarangStatus(String id) async {
    try {
      final response = await _apiClient.patch('/kategori-barang/$id/toggle-status');

      if (response.statusCode == 200) {
        final kategoriBarang = KategoriBarang.fromJson(response.data['data']);
        return Right(kategoriBarang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Kategori barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to toggle kategori barang status',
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