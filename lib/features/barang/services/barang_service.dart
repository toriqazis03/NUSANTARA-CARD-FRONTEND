import 'dart:math' as math;

import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../models/barang_scan_result.dart';
import '../models/models.dart';

class BarangService {
  final ApiClient _apiClient;

  BarangService(this._apiClient);

  // GET /api/barang - Get list barang dengan pagination dan filter
  Future<Either<Failure, BarangListResponse>> getBarang({
    int page = 1,
    int perPage = 10,
    String? search,
    int? kategoriBarangId,
    bool? aktif,
    String? prioritas,
    bool? mudahPecah,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (kategoriBarangId != null) {
        queryParams['kategori_barang_id'] = kategoriBarangId.toString();
      }
      if (aktif != null) {
        queryParams['aktif'] = aktif ? '1' : '0';
      }
      if (prioritas != null && prioritas.isNotEmpty) {
        queryParams['prioritas'] = prioritas;
      }
      if (mudahPecah != null) {
        queryParams['mudah_pecah'] = mudahPecah ? '1' : '0';
      }

      final response = await _apiClient.get(
        '/barang',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final barangListResponse = BarangListResponse.fromJson(response.data);
        return Right(barangListResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get barang',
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

  // GET /api/barang/stats - Get statistik barang
  Future<Either<Failure, BarangStatsResponse>> getBarangStats() async {
    try {
      final response = await _apiClient.get('/barang/stats');

      if (response.statusCode == 200) {
        final barangStatsResponse = BarangStatsResponse.fromJson(response.data);
        return Right(barangStatsResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get barang stats',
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

  // GET /api/barang/{id} - Get barang by ID
  Future<Either<Failure, Barang>> getBarangById(String id) async {
    try {
      final response = await _apiClient.get('/barang/$id');

      if (response.statusCode == 200) {
        final barang = Barang.fromJson(response.data['data']);
        return Right(barang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get barang',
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

  // POST /api/barang - Create new barang
  Future<Either<Failure, Barang>> createBarang(CreateBarangRequest request) async {
    try {
      final response = await _apiClient.post(
        '/barang',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final barang = Barang.fromJson(response.data['data']);
        return Right(barang);
      } else if (response.statusCode == 422) {
        final errors = response.data['errors'] as Map<String, dynamic>? ?? {};
        final errorMessages = errors.values.expand((e) => e as List).join(', ');
        return Left(ValidationFailure(
          message: 'Validation error: $errorMessages',
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to create barang',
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

  // PUT /api/barang/{id} - Update barang
  Future<Either<Failure, Barang>> updateBarang(String id, UpdateBarangRequest request) async {
    try {
      final response = await _apiClient.put(
        '/barang/$id',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final barang = Barang.fromJson(response.data['data']);
        return Right(barang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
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
          message: response.data['message'] ?? 'Failed to update barang',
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

  // DELETE /api/barang/{id} - Delete barang
  Future<Either<Failure, bool>> deleteBarang(String id) async {
    try {
      final response = await _apiClient.delete('/barang/$id');

      if (response.statusCode == 200) {
        return const Right(true);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to delete barang',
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

  // PATCH /api/barang/{id}/toggle-status - Toggle status aktif barang
  Future<Either<Failure, Barang>> toggleBarangStatus(String id) async {
    try {
      final response = await _apiClient.patch('/barang/$id/toggle-status');

      if (response.statusCode == 200) {
        final barang = Barang.fromJson(response.data['data']);
        return Right(barang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to toggle barang status',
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

  // POST /api/barang/scan - Scan barang QR/barcode
  Future<Either<Failure, BarangScanResult>> scanBarang(ScanBarangRequest request) async {
    try {
      print('DEBUG BarangService: Scanning barcode: ${request.barcode}');

      final response = await _apiClient.post(
        '/barang/scan',
        data: request.toJson(),
      );

      print('DEBUG BarangService: Scan response status: ${response.statusCode}');
      print('DEBUG BarangService: Scan response data: ${response.data}');

      if (response.statusCode == 200) {
        final barang = BarangScanResult.fromJson(response.data['data']);
        print('DEBUG BarangService: Barang found: ${barang.namaBarang}');
        return Right(barang);
      } else if (response.statusCode == 404) {
        print('DEBUG BarangService: Barang not found for barcode: ${request.barcode}');
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to scan barang',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG BarangService: Error scanning barcode: $e');
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }

  // GET /api/barang/search-by-code - Search barang by kode_barang (manual fallback)
  Future<Either<Failure, Barang>> searchBarangByCode(String kodeBarang) async {
    try {
      final queryParams = <String, String>{
        'kode_barang': kodeBarang,
      };

      final response = await _apiClient.get(
        '/barang/search-by-code',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final barang = Barang.fromJson(response.data['data']);
        return Right(barang);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to search barang',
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

  // GET /api/barang/{id}/qr-code - Generate QR code for barang
  Future<Either<Failure, QrCodeResponse>> generateQrCode(String id) async {
    try {
      final response = await _apiClient.get('/barang/$id/qr-code');

      if (response.statusCode == 200) {
        // Debug logging before parsing
        print('DEBUG BarangService: Raw response data type: ${response.data.runtimeType}');
        print('DEBUG BarangService: Response data keys: ${(response.data as Map).keys}');
        
        if (response.data['data'] != null) {
          final dataSection = response.data['data'] as Map<String, dynamic>;
          print('DEBUG BarangService: Data section keys: ${dataSection.keys}');
          print('DEBUG BarangService: QR code exists: ${dataSection.containsKey('qr_code')}');
          print('DEBUG BarangService: QR code value type: ${dataSection['qr_code']?.runtimeType}');
          
          if (dataSection['qr_code'] != null) {
            final qrCode = dataSection['qr_code'] as String;
            print('DEBUG BarangService: QR code length: ${qrCode.length}');
            print('DEBUG BarangService: QR code prefix: ${qrCode.substring(0, math.min(50, qrCode.length))}');
          } else {
            print('DEBUG BarangService: QR code is NULL in data section');
          }
        }
        
        final qrCodeResponse = QrCodeResponse.fromJson(response.data);
        print('DEBUG BarangService: Parsed QR code: ${qrCodeResponse.qrCode?.length ?? 'NULL'}');
        
        return Right(qrCodeResponse);
      } else if (response.statusCode == 404) {
        return Left(ServerFailure(
          message: 'Barang tidak ditemukan',
          code: 404,
        ));
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to generate QR code',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      print('DEBUG BarangService: Exception in generateQrCode: $e');
      return Left(ServerFailure(
        message: e.toString(),
        code: 500,
      ));
    }
  }
}