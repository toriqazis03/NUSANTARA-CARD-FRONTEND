import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../models/optimization_algorithm.dart';
import '../models/optimization_log.dart';
import '../models/warehouse_state.dart';
import 'optimization_auth_helper.dart';

class OptimizationService {
  final String baseUrl = AppConstants.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    return await OptimizationAuthHelper.getHeaders();
  }

  // Start Simulated Annealing optimization
  Future<OptimizationLog> startSimulatedAnnealing({
    double? temperatureInitial,
    double? temperatureFinal,
    double? coolingRate,
    int? maxIterations,
    String? targetOptimasi,
  }) async {
    try {
      final headers = await _getHeaders();

      Map<String, dynamic> body = {};
      
      if (temperatureInitial != null) body['temperature_initial'] = temperatureInitial;
      if (temperatureFinal != null) body['temperature_final'] = temperatureFinal;
      if (coolingRate != null) body['cooling_rate'] = coolingRate;
      if (maxIterations != null) body['max_iterations'] = maxIterations;
      if (targetOptimasi != null) body['target_optimasi'] = targetOptimasi;

      final response = await http.post(
        Uri.parse('$baseUrl/optimization/simulated-annealing'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Start SA - Status: ${response.statusCode}');
      print('Start SA - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return OptimizationLog.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to start optimization');
        }
      } else {
        throw Exception('Failed to start optimization: ${response.statusCode}');
      }
    } catch (e) {
      print('Error starting optimization: $e');
      throw Exception('Failed to start optimization: $e');
    }
  }

  // Get optimization status
  Future<OptimizationLog> getOptimizationStatus(int logOptimasiId) async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/optimization/$logOptimasiId/status'),
        headers: headers,
      );

      print('Get Status - Status: ${response.statusCode}');
      print('Get Status - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return OptimizationLog.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get status');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Optimization log not found');
      } else {
        throw Exception('Failed to get status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting optimization status: $e');
      throw Exception('Failed to get optimization status: $e');
    }
  }

  // Get current warehouse state
  Future<WarehouseState> getWarehouseState() async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/optimization/warehouse-state'),
        headers: headers,
      );

      print('Get Warehouse State - Status: ${response.statusCode}');
      print('Get Warehouse State - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return WarehouseState.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get warehouse state');
        }
      } else {
        throw Exception('Failed to get warehouse state: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting warehouse state: $e');
      throw Exception('Failed to get warehouse state: $e');
    }
  }

  // Get available optimization algorithms
  Future<List<OptimizationAlgorithm>> getAlgorithms() async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/optimization/algorithms'),
        headers: headers,
      );

      print('Get Algorithms - Status: ${response.statusCode}');
      print('Get Algorithms - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          final algorithmsData = responseData['data'] as List;
          return algorithmsData
              .map((algorithm) => OptimizationAlgorithm.fromJson(algorithm))
              .toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get algorithms');
        }
      } else {
        throw Exception('Failed to get algorithms: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting algorithms: $e');
      throw Exception('Failed to get algorithms: $e');
    }
  }

  // Run Simulated Annealing optimization (synchronous)
  Future<OptimizationLog> runSimulatedAnnealing({
    List<int>? gudangIds,
    List<int>? barangIds,
    String? prioritasOptimasi = 'balanced',
    double? targetUtilisasi = 95.0,
    String? keterangan,
  }) async {
    try {
      final headers = await _getHeaders();

      final body = <String, dynamic>{
        'prioritas_optimasi': prioritasOptimasi,
        'target_utilisasi': targetUtilisasi,
      };

      if (gudangIds != null && gudangIds.isNotEmpty) body['gudang_ids'] = gudangIds;
      if (barangIds != null && barangIds.isNotEmpty) body['barang_ids'] = barangIds;
      if (keterangan != null) body['keterangan'] = keterangan;

      final response = await http.post(
        Uri.parse('$baseUrl/optimization/simulated-annealing'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Run Simulated Annealing - Status: ${response.statusCode}');
      print('Run Simulated Annealing - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          return OptimizationLog.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to run optimization');
        }
      } else if (response.statusCode == 422) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Validation error');
      } else {
        throw Exception('Failed to run optimization: ${response.statusCode}');
      }
    } catch (e) {
      print('Error running simulated annealing: $e');
      throw Exception('Failed to run optimization: $e');
    }
  }

  // Get optimization logs with filtering
  Future<Map<String, dynamic>> getOptimizationLogs({
    int page = 1,
    int perPage = 10,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final headers = await _getHeaders();

      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (status != null) queryParams['status'] = status;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final uri = Uri.parse('$baseUrl/log-optimasi').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(uri, headers: headers);

      print('Get Optimization Logs - Status: ${response.statusCode}');
      print('Get Optimization Logs - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          final logsData = responseData['data']['data'] as List;
          final logs = logsData
              .map((log) => OptimizationLog.fromJson(log))
              .toList();

          return {
            'logs': logs,
            'pagination': {
              'current_page': responseData['data']['current_page'],
              'last_page': responseData['data']['last_page'],
              'per_page': responseData['data']['per_page'],
              'total': responseData['data']['total'],
            },
          };
        } else {
          throw Exception(responseData['message'] ?? 'Failed to get optimization logs');
        }
      } else {
        throw Exception('Failed to get optimization logs: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting optimization logs: $e');
      throw Exception('Failed to get optimization logs: $e');
    }
  }

  // Get optimization statistics
  Future<Map<String, dynamic>> getOptimizationStatistics({
    String? startDate,
    String? endDate,
  }) async {
    try {
      final headers = await _getHeaders();

      final queryParams = <String, String>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final uri = Uri.parse('$baseUrl/log-optimasi/statistics').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final response = await http.get(uri, headers: headers);

      print('Get Optimization Statistics - Status: ${response.statusCode}');
      print('Get Optimization Statistics - Body: ${response.body}');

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
      print('Error getting optimization statistics: $e');
      throw Exception('Failed to get optimization statistics: $e');
    }
  }

  // Cancel running optimization
  Future<bool> cancelOptimization(int logOptimasiId) async {
    try {
      final headers = await _getHeaders();

      final response = await http.post(
        Uri.parse('$baseUrl/optimization/$logOptimasiId/cancel'),
        headers: headers,
      );

      print('Cancel Optimization - Status: ${response.statusCode}');
      print('Cancel Optimization - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['status'] == 'success';
      } else if (response.statusCode == 404) {
        throw Exception('Optimization log not found');
      } else {
        throw Exception('Failed to cancel optimization: ${response.statusCode}');
      }
    } catch (e) {
      print('Error canceling optimization: $e');
      throw Exception('Failed to cancel optimization: $e');
    }
  }
}