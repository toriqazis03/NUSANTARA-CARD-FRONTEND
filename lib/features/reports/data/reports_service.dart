import '../../../core/network/api_client.dart';
import 'reports_model.dart';

class ReportsService {
  final ApiClient _apiClient;

  ReportsService(this._apiClient);

  // Daily Report
  Future<DailyReport> getDailyReport({String? date}) async {
    try {
      final params = <String, dynamic>{};
      if (date != null) {
        params['date'] = date;
      }

      final response = await _apiClient.get('/reports/daily', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return DailyReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch daily report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching daily report: $e');
      // Return dummy data as fallback
      return DailyReport.dummy();
    }
  }

  // Weekly Report
  Future<WeeklyReport> getWeeklyReport({String? weekStart}) async {
    try {
      final params = <String, dynamic>{};
      if (weekStart != null) {
        params['week_start'] = weekStart;
      }

      final response = await _apiClient.get('/reports/weekly', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return WeeklyReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch weekly report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching weekly report: $e');
      // Return dummy data as fallback
      return WeeklyReport.dummy();
    }
  }

  // Inventory Report
  Future<InventoryReport> getInventoryReport({int? warehouseId}) async {
    try {
      final params = <String, dynamic>{};
      if (warehouseId != null) {
        params['warehouse_id'] = warehouseId;
      }

      final response = await _apiClient.get('/reports/inventory', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return InventoryReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch inventory report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching inventory report: $e');
      // Return dummy data as fallback
      return InventoryReport.dummy();
    }
  }

  // Team Performance Report
  Future<TeamPerformanceReport> getTeamPerformanceReport({
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (period != null) {
        params['period'] = period;
      }
      if (startDate != null) {
        params['start_date'] = startDate;
      }
      if (endDate != null) {
        params['end_date'] = endDate;
      }

      final response = await _apiClient.get('/reports/team-performance', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return TeamPerformanceReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch team performance report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching team performance report: $e');
      // Return dummy data as fallback
      return TeamPerformanceReport.dummy();
    }
  }

  // Warehouse Capacity Report
  Future<WarehouseCapacityReport> getWarehouseCapacityReport() async {
    try {
      final response = await _apiClient.get('/reports/warehouse-capacity');
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return WarehouseCapacityReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch warehouse capacity report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching warehouse capacity report: $e');
      // Return dummy data as fallback
      return WarehouseCapacityReport.dummy();
    }
  }

  // Optimization Report
  Future<OptimizationReport> getOptimizationReport({String? period}) async {
    try {
      final params = <String, dynamic>{};
      if (period != null) {
        params['period'] = period;
      }

      final response = await _apiClient.get('/reports/optimization', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return OptimizationReport.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch optimization report: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching optimization report: $e');
      // Return dummy data as fallback
      return OptimizationReport.dummy();
    }
  }

  // Latest Reports
  Future<LatestReports> getLatestReports({int limit = 5}) async {
    try {
      final params = <String, dynamic>{
        'limit': limit,
      };

      final response = await _apiClient.get('/reports/latest', queryParameters: params);
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return LatestReports.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to fetch latest reports: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching latest reports: $e');
      // Return dummy data as fallback
      return LatestReports.dummy();
    }
  }

  // Helper method to get available periods for team performance
  List<String> getAvailablePeriods() {
    return ['week', 'month', 'quarter', 'year'];
  }

  // Helper method to get available periods for optimization
  List<String> getOptimizationPeriods() {
    return ['week', 'month', 'quarter'];
  }

  // Helper method to format date for API
  String formatDateForApi(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Helper method to get start of week
  DateTime getStartOfWeek(DateTime date) {
    final difference = date.weekday - 1;
    return date.subtract(Duration(days: difference));
  }

  // Helper method to get current period dates
  Map<String, String> getCurrentPeriodDates(String period) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (period.toLowerCase()) {
      case 'week':
        startDate = getStartOfWeek(now);
        break;
      case 'month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'quarter':
        final quarterStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        startDate = DateTime(now.year, quarterStartMonth, 1);
        break;
      case 'year':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        startDate = getStartOfWeek(now);
    }

    return {
      'start_date': formatDateForApi(startDate),
      'end_date': formatDateForApi(endDate),
    };
  }
}