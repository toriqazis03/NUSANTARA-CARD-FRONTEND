import 'package:flutter/foundation.dart';

import '../data/analytics_model.dart';
import '../data/analytics_service.dart';

enum AnalyticsState {
  initial,
  loading,
  loaded,
  error,
}

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _analyticsService;

  AnalyticsProvider(this._analyticsService);

  AnalyticsState _state = AnalyticsState.initial;
  AnalyticsDashboard? _dashboardData;
  String? _errorMessage;
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.month;

  // Getters
  AnalyticsState get state => _state;
  AnalyticsDashboard? get dashboardData => _dashboardData;
  String? get errorMessage => _errorMessage;
  AnalyticsPeriod get selectedPeriod => _selectedPeriod;
  bool get isLoading => _state == AnalyticsState.loading;
  bool get hasData => _dashboardData != null;

  // Load dashboard analytics
  Future<void> loadDashboardAnalytics({
    AnalyticsPeriod? period,
    bool forceRefresh = false,
  }) async {
    // If we already have data and not force refreshing, don't reload
    if (_dashboardData != null && !forceRefresh && _state == AnalyticsState.loaded) {
      return;
    }

    _setState(AnalyticsState.loading);
    _clearError();

    if (period != null) {
      _selectedPeriod = period;
    }

    final result = await _analyticsService.getDashboardAnalytics(
      period: _selectedPeriod,
    );

    result.fold(
      (failure) {
        _setState(AnalyticsState.error);
        _errorMessage = failure.message;
      },
      (dashboardData) {
        _dashboardData = dashboardData;
        _setState(AnalyticsState.loaded);
      },
    );
  }

  // Refresh dashboard data
  Future<void> refreshDashboardAnalytics() async {
    await loadDashboardAnalytics(forceRefresh: true);
  }

  // Change analytics period
  Future<void> changePeriod(AnalyticsPeriod period) async {
    if (_selectedPeriod != period) {
      _selectedPeriod = period;
      await loadDashboardAnalytics(period: period, forceRefresh: true);
    }
  }

  // Clear error
  void clearError() {
    _clearError();
    notifyListeners();
  }

  // Private methods
  void _setState(AnalyticsState newState) {
    _state = newState;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Reset data
  void reset() {
    _state = AnalyticsState.initial;
    _dashboardData = null;
    _errorMessage = null;
    _selectedPeriod = AnalyticsPeriod.month;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}