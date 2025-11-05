import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import 'analytics_model.dart';

class AnalyticsService {
  final ApiClient _apiClient;

  AnalyticsService(this._apiClient);

  Future<Either<Failure, AnalyticsDashboard>> getDashboardAnalytics({
    AnalyticsPeriod period = AnalyticsPeriod.month,
  }) async {
    try {
      // For now, always return dummy data for testing
      // TODO: Uncomment this when API is ready
      /*
      final response = await _apiClient.get(
        '/api/analytics',
        queryParameters: {
          'period': period.value,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        final analytics = AnalyticsDashboard.fromJson(
          responseData['data'] as Map<String, dynamic>,
        );
        return Right(analytics);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to get analytics data',
          code: response.statusCode,
        ));
      }
      */
      
      // Simulate network delay and return dummy data
      await Future.delayed(const Duration(milliseconds: 800));
      return Right(AnalyticsDashboard.createDummy());
    } catch (e) {
      // If any error, return dummy data
      return Right(AnalyticsDashboard.createDummy());
    }
  }

  // Method to get dummy data directly (for testing/development)
  Future<Either<Failure, AnalyticsDashboard>> getDummyAnalytics() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(AnalyticsDashboard.createDummy());
  }
}