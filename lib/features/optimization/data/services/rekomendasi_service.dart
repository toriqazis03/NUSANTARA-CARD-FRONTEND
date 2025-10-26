import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../models/rekomendasi_penempatan.dart';
import 'optimization_auth_helper.dart';

class RekomendasiService {
  final String baseUrl = AppConstants.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    return await OptimizationAuthHelper.getHeaders();
  }

  // Get placement recommendations with filtering
  Future<Map<String, dynamic>> getRekommendasi({
    String? status,
    int? logOptimasiId,
    String? prioritas,
    int page = 1,
  }) async {
    try {
      final headers = await _getHeaders();
      
      Map<String, dynamic> queryParams = {'page': page.toString()};
      
      if (status != null) queryParams['status'] = status;
      if (logOptimasiId != null) queryParams['log_optimasi_id'] = logOptimasiId.toString();
      if (prioritas != null) queryParams['prioritas'] = prioritas;

      final uri = Uri.parse('$baseUrl/rekomendasi-penempatan').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(uri, headers: headers);

      print('Get Rekomendasi - Status: ${response.statusCode}');
      print('Get Rekomendasi - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          final data = responseData['data'];
          final rekomendasiList = (data['data'] as List)
              .map((item) => RekomendasiPenempatan.fromJson(item))
              .toList();
          
          return {
            'current_page': data['current_page'],
            'total': data['total'],
            'per_page': data['per_page'],
            'data': rekomendasiList,
          };
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get rekomendasi');
        }
      } else {
        throw Exception('Failed to get rekomendasi: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting rekomendasi: $e');
      throw Exception('Failed to get rekomendasi: $e');
    }
  }

  // Store placement recommendations
  Future<Map<String, dynamic>> storeRekomendasi({
    required int logOptimasiId,
    required List<Map<String, dynamic>> rekomendasi,
  }) async {
    try {
      final headers = await _getHeaders();

      final body = {
        'log_optimasi_id': logOptimasiId,
        'rekomendasi': rekomendasi,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/rekomendasi-penempatan'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Store Rekomendasi - Status: ${response.statusCode}');
      print('Store Rekomendasi - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        } else {
          throw Exception(responseData['message'] ?? 'Failed to store rekomendasi');
        }
      } else if (response.statusCode == 422) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Validation error');
      } else {
        throw Exception('Failed to store rekomendasi: ${response.statusCode}');
      }
    } catch (e) {
      print('Error storing rekomendasi: $e');
      throw Exception('Failed to store rekomendasi: $e');
    }
  }

  // Update recommendation status
  Future<RekomendasiPenempatan> updateRekomendasiStatus({
    required int id,
    required String status,
    String? catatan,
    String? catatanManager,
    String? targetPenerapan,
    int? disetujuiOleh,
  }) async {
    try {
      final headers = await _getHeaders();

      Map<String, dynamic> body = {'status': status};
      
      if (catatan != null) body['catatan'] = catatan;
      if (catatanManager != null) body['catatan_manager'] = catatanManager;
      if (targetPenerapan != null) body['target_penerapan'] = targetPenerapan;
      if (disetujuiOleh != null) body['disetujui_oleh'] = disetujuiOleh;

      final response = await http.patch(
        Uri.parse('$baseUrl/rekomendasi-penempatan/$id/status'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Update Status - Status: ${response.statusCode}');
      print('Update Status - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return RekomendasiPenempatan.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to update status');
        }
      } else if (response.statusCode == 422) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Validation error');
      } else if (response.statusCode == 404) {
        throw Exception('Rekomendasi not found');
      } else {
        throw Exception('Failed to update status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating status: $e');
      throw Exception('Failed to update status: $e');
    }
  }

  // Get recommendation by ID
  Future<RekomendasiPenempatan> getRekomendasiById(int id) async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/rekomendasi-penempatan/$id'),
        headers: headers,
      );

      print('Get Rekomendasi by ID - Status: ${response.statusCode}');
      print('Get Rekomendasi by ID - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return RekomendasiPenempatan.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get rekomendasi');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Rekomendasi not found');
      } else {
        throw Exception('Failed to get rekomendasi: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting rekomendasi by ID: $e');
      throw Exception('Failed to get rekomendasi: $e');
    }
  }

  // Delete recommendation
  Future<bool> deleteRekomendasi(int id) async {
    try {
      final headers = await _getHeaders();

      final response = await http.delete(
        Uri.parse('$baseUrl/rekomendasi-penempatan/$id'),
        headers: headers,
      );

      print('Delete Rekomendasi - Status: ${response.statusCode}');
      print('Delete Rekomendasi - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['status'] == 'success';
      } else if (response.statusCode == 404) {
        throw Exception('Rekomendasi not found');
      } else {
        throw Exception('Failed to delete rekomendasi: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting rekomendasi: $e');
      throw Exception('Failed to delete rekomendasi: $e');
    }
  }

  // Bulk approve recommendations
  Future<Map<String, dynamic>> bulkApproveRekomendasi({
    required List<int> rekomendasiIds,
    String? catatan,
  }) async {
    try {
      final headers = await _getHeaders();

      final body = {
        'rekomendasi_ids': rekomendasiIds,
        if (catatan != null) 'catatan': catatan,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/rekomendasi-penempatan/bulk-approve'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Bulk Approve - Status: ${response.statusCode}');
      print('Bulk Approve - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        } else {
          throw Exception(responseData['message'] ?? 'Failed to bulk approve');
        }
      } else {
        throw Exception('Failed to bulk approve: ${response.statusCode}');
      }
    } catch (e) {
      print('Error bulk approving: $e');
      throw Exception('Failed to bulk approve: $e');
    }
  }

  // Get recommendation statistics
  Future<Map<String, dynamic>> getStatistics({int? logOptimasiId}) async {
    try {
      final headers = await _getHeaders();
      
      Map<String, dynamic> queryParams = {};
      if (logOptimasiId != null) queryParams['log_optimasi_id'] = logOptimasiId.toString();
      
      final uri = Uri.parse('$baseUrl/rekomendasi-penempatan/statistics').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final response = await http.get(uri, headers: headers);

      print('Get Statistics - Status: ${response.statusCode}');
      print('Get Statistics - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return responseData['data'];
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get statistics');
        }
      } else {
        throw Exception('Failed to get statistics: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting statistics: $e');
      throw Exception('Failed to get statistics: $e');
    }
  }
}