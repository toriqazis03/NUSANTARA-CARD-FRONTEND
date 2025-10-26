import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../models/penempatan_barang_models.dart';

class PenempatanBarangService {
  final ApiClient _apiClient;

  PenempatanBarangService(this._apiClient);

  // GET /api/penempatan-barang - Get list penempatan barang dengan pagination dan filter
  Future<Either<Failure, PenempatanBarangListResponse>> getPenempatanBarang({
    int page = 1,
    int perPage = 10,
    int? gudangId,
    int? areaGudangId,
    String? status,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (gudangId != null) {
        queryParams['gudang_id'] = gudangId.toString();
      }
      if (areaGudangId != null) {
        queryParams['area_gudang_id'] = areaGudangId.toString();
      }
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      print('DEBUG PenempatanBarangService: Getting penempatan barang with params: $queryParams');

      final response = await _apiClient.get(
        '/penempatan-barang',
        queryParameters: queryParams,
      );

      print('DEBUG PenempatanBarangService: Response status: ${response.statusCode}');
      print('DEBUG PenempatanBarangService: Response data keys: ${response.data?.keys}');

      if (response.statusCode == 200) {
        final penempatanList = PenempatanBarangListResponse.fromJson(response.data['data']);
        print('DEBUG PenempatanBarangService: Found ${penempatanList.data.length} penempatan items');
        return Right(penempatanList);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get penempatan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error getting penempatan barang: $e');
      return Left(ServerFailure(
        message: 'Error getting penempatan barang: $e',
        code: 500,
      ));
    }
  }

  // POST /api/penempatan-barang - Create new penempatan barang
  Future<Either<Failure, PenempatanBarang>> createPenempatanBarang(
    CreatePenempatanBarangRequest request,
  ) async {
    try {
      print('DEBUG PenempatanBarangService: Creating penempatan barang: ${request.toJson()}');

      final response = await _apiClient.post(
        '/penempatan-barang',
        data: request.toJson(),
      );

      print('DEBUG PenempatanBarangService: Create response status: ${response.statusCode}');
      print('DEBUG PenempatanBarangService: Create response data: ${response.data}');

      if (response.statusCode == 201) {
        final penempatan = PenempatanBarang.fromJson(response.data['data']);
        print('DEBUG PenempatanBarangService: Penempatan created successfully: ${penempatan.id}');
        return Right(penempatan);
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>?;
        final errorMessage = errors?.values.first?.first ?? 'Validation failed';
        return Left(ServerFailure(
          message: errorMessage,
          code: 422,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create penempatan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error creating penempatan barang: $e');
      return Left(ServerFailure(
        message: 'Error creating penempatan barang: $e',
        code: 500,
      ));
    }
  }

  // GET /api/penempatan-barang/{id} - Get detail penempatan barang
  Future<Either<Failure, PenempatanBarang>> getPenempatanBarangById(int id) async {
    try {
      print('DEBUG PenempatanBarangService: Getting penempatan barang by ID: $id');

      final response = await _apiClient.get('/penempatan-barang/$id');

      print('DEBUG PenempatanBarangService: Detail response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final penempatan = PenempatanBarang.fromJson(response.data['data']);
        print('DEBUG PenempatanBarangService: Penempatan found: ${penempatan.id}');
        return Right(penempatan);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Penempatan barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get penempatan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error getting penempatan barang: $e');
      return Left(ServerFailure(
        message: 'Error getting penempatan barang: $e',
        code: 500,
      ));
    }
  }

  // PUT /api/penempatan-barang/{id} - Update penempatan barang
  Future<Either<Failure, PenempatanBarang>> updatePenempatanBarang(
    int id,
    UpdatePenempatanBarangRequest request,
  ) async {
    try {
      print('DEBUG PenempatanBarangService: Updating penempatan barang $id: ${request.toJson()}');

      final response = await _apiClient.put(
        '/penempatan-barang/$id',
        data: request.toJson(),
      );

      print('DEBUG PenempatanBarangService: Update response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final penempatan = PenempatanBarang.fromJson(response.data['data']);
        print('DEBUG PenempatanBarangService: Penempatan updated successfully: ${penempatan.id}');
        return Right(penempatan);
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>?;
        final errorMessage = errors?.values.first?.first ?? 'Validation failed';
        return Left(ServerFailure(
          message: errorMessage,
          code: 422,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to update penempatan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error updating penempatan barang: $e');
      return Left(ServerFailure(
        message: 'Error updating penempatan barang: $e',
        code: 500,
      ));
    }
  }

  // DELETE /api/penempatan-barang/{id} - Delete penempatan barang
  Future<Either<Failure, void>> deletePenempatanBarang(int id) async {
    try {
      print('DEBUG PenempatanBarangService: Deleting penempatan barang: $id');

      final response = await _apiClient.delete('/penempatan-barang/$id');

      print('DEBUG PenempatanBarangService: Delete response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('DEBUG PenempatanBarangService: Penempatan deleted successfully');
        return const Right(null);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete penempatan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error deleting penempatan barang: $e');
      return Left(ServerFailure(
        message: 'Error deleting penempatan barang: $e',
        code: 500,
      ));
    }
  }

  // GET /api/penempatan-barang/area/{areaId}/kapasitas - Check area capacity
  Future<Either<Failure, KapasitasAreaResponse>> getKapasitasArea(int areaId) async {
    try {
      print('DEBUG PenempatanBarangService: Getting area capacity for area: $areaId');

      final response = await _apiClient.get('/penempatan-barang/area/$areaId/kapasitas');

      print('DEBUG PenempatanBarangService: Capacity response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final kapasitas = KapasitasAreaResponse.fromJson(response.data['data']);
        print('DEBUG PenempatanBarangService: Area capacity - Used: ${kapasitas.volumeTerpakai}, Available: ${kapasitas.volumeTersisa}');
        return Right(kapasitas);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get area capacity',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error getting area capacity: $e');
      return Left(ServerFailure(
        message: 'Error getting area capacity: $e',
        code: 500,
      ));
    }
  }

  // GET /api/penempatan-barang/barang/{barangId}/histori - Get barang placement history
  Future<Either<Failure, List<PenempatanBarang>>> getHistoriPenempatan(int barangId) async {
    try {
      print('DEBUG PenempatanBarangService: Getting placement history for barang: $barangId');

      final response = await _apiClient.get('/penempatan-barang/barang/$barangId/histori');

      print('DEBUG PenempatanBarangService: History response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        final histori = data.map((e) => PenempatanBarang.fromJson(e)).toList();
        print('DEBUG PenempatanBarangService: Found ${histori.length} history items');
        return Right(histori);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get placement history',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error getting placement history: $e');
      return Left(ServerFailure(
        message: 'Error getting placement history: $e',
        code: 500,
      ));
    }
  }

  // GET /api/penempatan-barang/kadaluarsa - Get items approaching expiry
  Future<Either<Failure, List<PenempatanBarang>>> getBarangMendekatiKadaluarsa({
    int hari = 7,
  }) async {
    try {
      final queryParams = <String, String>{
        'hari': hari.toString(),
      };

      print('DEBUG PenempatanBarangService: Getting items approaching expiry in $hari days');

      final response = await _apiClient.get(
        '/penempatan-barang/kadaluarsa',
        queryParameters: queryParams,
      );

      print('DEBUG PenempatanBarangService: Expiry response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        final barangKadaluarsa = data.map((e) => PenempatanBarang.fromJson(e)).toList();
        print('DEBUG PenempatanBarangService: Found ${barangKadaluarsa.length} items approaching expiry');
        return Right(barangKadaluarsa);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get expiring items',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG PenempatanBarangService: Error getting expiring items: $e');
      return Left(ServerFailure(
        message: 'Error getting expiring items: $e',
        code: 500,
      ));
    }
  }
}