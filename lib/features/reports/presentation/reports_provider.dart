import 'package:flutter/material.dart';

import '../data/reports_model.dart';
import '../data/reports_service.dart';

class ReportsProvider with ChangeNotifier {
  final ReportsService _reportsService;

  ReportsProvider(this._reportsService);

  // Loading states
  bool _isLoadingDaily = false;
  bool _isLoadingWeekly = false;
  bool _isLoadingInventory = false;
  bool _isLoadingTeamPerformance = false;
  bool _isLoadingWarehouseCapacity = false;
  bool _isLoadingOptimization = false;
  bool _isLoadingLatest = false;

  // Error states
  String? _dailyError;
  String? _weeklyError;
  String? _inventoryError;
  String? _teamPerformanceError;
  String? _warehouseCapacityError;
  String? _optimizationError;
  String? _latestError;

  // Reports data
  DailyReport? _dailyReport;
  WeeklyReport? _weeklyReport;
  InventoryReport? _inventoryReport;
  TeamPerformanceReport? _teamPerformanceReport;
  WarehouseCapacityReport? _warehouseCapacityReport;
  OptimizationReport? _optimizationReport;
  LatestReports? _latestReports;

  // Filters
  String? _selectedDate;
  String? _selectedWeekStart;
  int? _selectedWarehouseId;
  String _selectedPeriod = 'month';
  String? _customStartDate;
  String? _customEndDate;

  // Getters for loading states
  bool get isLoadingDaily => _isLoadingDaily;
  bool get isLoadingWeekly => _isLoadingWeekly;
  bool get isLoadingInventory => _isLoadingInventory;
  bool get isLoadingTeamPerformance => _isLoadingTeamPerformance;
  bool get isLoadingWarehouseCapacity => _isLoadingWarehouseCapacity;
  bool get isLoadingOptimization => _isLoadingOptimization;
  bool get isLoadingLatest => _isLoadingLatest;

  // Getters for error states
  String? get dailyError => _dailyError;
  String? get weeklyError => _weeklyError;
  String? get inventoryError => _inventoryError;
  String? get teamPerformanceError => _teamPerformanceError;
  String? get warehouseCapacityError => _warehouseCapacityError;
  String? get optimizationError => _optimizationError;
  String? get latestError => _latestError;

  // Getters for reports data
  DailyReport? get dailyReport => _dailyReport;
  WeeklyReport? get weeklyReport => _weeklyReport;
  InventoryReport? get inventoryReport => _inventoryReport;
  TeamPerformanceReport? get teamPerformanceReport => _teamPerformanceReport;
  WarehouseCapacityReport? get warehouseCapacityReport => _warehouseCapacityReport;
  OptimizationReport? get optimizationReport => _optimizationReport;
  LatestReports? get latestReports => _latestReports;

  // Getters for filters
  String? get selectedDate => _selectedDate;
  String? get selectedWeekStart => _selectedWeekStart;
  int? get selectedWarehouseId => _selectedWarehouseId;
  String get selectedPeriod => _selectedPeriod;
  String? get customStartDate => _customStartDate;
  String? get customEndDate => _customEndDate;

  // Daily Report
  Future<void> loadDailyReport({String? date}) async {
    _isLoadingDaily = true;
    _dailyError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getDailyReport(date: date);
      _dailyReport = report;
      _selectedDate = date;
    } catch (e) {
      _dailyError = e.toString();
    } finally {
      _isLoadingDaily = false;
      notifyListeners();
    }
  }

  // Weekly Report
  Future<void> loadWeeklyReport({String? weekStart}) async {
    _isLoadingWeekly = true;
    _weeklyError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getWeeklyReport(weekStart: weekStart);
      _weeklyReport = report;
      _selectedWeekStart = weekStart;
    } catch (e) {
      _weeklyError = e.toString();
    } finally {
      _isLoadingWeekly = false;
      notifyListeners();
    }
  }

  // Inventory Report
  Future<void> loadInventoryReport({int? warehouseId}) async {
    _isLoadingInventory = true;
    _inventoryError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getInventoryReport(warehouseId: warehouseId);
      _inventoryReport = report;
      _selectedWarehouseId = warehouseId;
    } catch (e) {
      _inventoryError = e.toString();
    } finally {
      _isLoadingInventory = false;
      notifyListeners();
    }
  }

  // Team Performance Report
  Future<void> loadTeamPerformanceReport({
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    _isLoadingTeamPerformance = true;
    _teamPerformanceError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getTeamPerformanceReport(
        period: period,
        startDate: startDate,
        endDate: endDate,
      );
      _teamPerformanceReport = report;
      _selectedPeriod = period ?? _selectedPeriod;
      _customStartDate = startDate;
      _customEndDate = endDate;
    } catch (e) {
      _teamPerformanceError = e.toString();
    } finally {
      _isLoadingTeamPerformance = false;
      notifyListeners();
    }
  }

  // Warehouse Capacity Report
  Future<void> loadWarehouseCapacityReport() async {
    _isLoadingWarehouseCapacity = true;
    _warehouseCapacityError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getWarehouseCapacityReport();
      _warehouseCapacityReport = report;
    } catch (e) {
      _warehouseCapacityError = e.toString();
    } finally {
      _isLoadingWarehouseCapacity = false;
      notifyListeners();
    }
  }

  // Optimization Report
  Future<void> loadOptimizationReport({String? period}) async {
    _isLoadingOptimization = true;
    _optimizationError = null;
    notifyListeners();

    try {
      final report = await _reportsService.getOptimizationReport(period: period);
      _optimizationReport = report;
      if (period != null) {
        _selectedPeriod = period;
      }
    } catch (e) {
      _optimizationError = e.toString();
    } finally {
      _isLoadingOptimization = false;
      notifyListeners();
    }
  }

  // Latest Reports
  Future<void> loadLatestReports({int limit = 5}) async {
    _isLoadingLatest = true;
    _latestError = null;
    notifyListeners();

    try {
      final reports = await _reportsService.getLatestReports(limit: limit);
      _latestReports = reports;
    } catch (e) {
      _latestError = e.toString();
    } finally {
      _isLoadingLatest = false;
      notifyListeners();
    }
  }

  // Filter methods
  void setSelectedDate(String? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setSelectedWeekStart(String? weekStart) {
    _selectedWeekStart = weekStart;
    notifyListeners();
  }

  void setSelectedWarehouseId(int? warehouseId) {
    _selectedWarehouseId = warehouseId;
    notifyListeners();
  }

  void setSelectedPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  void setCustomDateRange(String? startDate, String? endDate) {
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
  }

  // Helper methods
  void clearAllFilters() {
    _selectedDate = null;
    _selectedWeekStart = null;
    _selectedWarehouseId = null;
    _selectedPeriod = 'month';
    _customStartDate = null;
    _customEndDate = null;
    notifyListeners();
  }

  void clearDailyReport() {
    _dailyReport = null;
    _dailyError = null;
    notifyListeners();
  }

  void clearWeeklyReport() {
    _weeklyReport = null;
    _weeklyError = null;
    notifyListeners();
  }

  void clearInventoryReport() {
    _inventoryReport = null;
    _inventoryError = null;
    notifyListeners();
  }

  void clearTeamPerformanceReport() {
    _teamPerformanceReport = null;
    _teamPerformanceError = null;
    notifyListeners();
  }

  void clearWarehouseCapacityReport() {
    _warehouseCapacityReport = null;
    _warehouseCapacityError = null;
    notifyListeners();
  }

  void clearOptimizationReport() {
    _optimizationReport = null;
    _optimizationError = null;
    notifyListeners();
  }

  void clearLatestReports() {
    _latestReports = null;
    _latestError = null;
    notifyListeners();
  }

  void clearAllReports() {
    clearDailyReport();
    clearWeeklyReport();
    clearInventoryReport();
    clearTeamPerformanceReport();
    clearWarehouseCapacityReport();
    clearOptimizationReport();
    clearLatestReports();
  }

  // Refresh methods
  Future<void> refreshAllReports() async {
    await Future.wait([
      loadDailyReport(date: _selectedDate),
      loadWeeklyReport(weekStart: _selectedWeekStart),
      loadInventoryReport(warehouseId: _selectedWarehouseId),
      loadTeamPerformanceReport(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
      ),
      loadWarehouseCapacityReport(),
      loadOptimizationReport(period: _selectedPeriod),
      loadLatestReports(),
    ]);
  }

  Future<void> refreshLatestData() async {
    await loadLatestReports();
  }

  // Validation methods
  bool hasAnyError() {
    return _dailyError != null ||
        _weeklyError != null ||
        _inventoryError != null ||
        _teamPerformanceError != null ||
        _warehouseCapacityError != null ||
        _optimizationError != null ||
        _latestError != null;
  }

  bool isLoadingAny() {
    return _isLoadingDaily ||
        _isLoadingWeekly ||
        _isLoadingInventory ||
        _isLoadingTeamPerformance ||
        _isLoadingWarehouseCapacity ||
        _isLoadingOptimization ||
        _isLoadingLatest;
  }

  bool hasAnyData() {
    return _dailyReport != null ||
        _weeklyReport != null ||
        _inventoryReport != null ||
        _teamPerformanceReport != null ||
        _warehouseCapacityReport != null ||
        _optimizationReport != null ||
        _latestReports != null;
  }

  // Available options for filters
  List<String> getAvailablePeriods() {
    return _reportsService.getAvailablePeriods();
  }

  List<String> getOptimizationPeriods() {
    return _reportsService.getOptimizationPeriods();
  }

  // Date formatting helper
  String formatDateForDisplay(String apiDate) {
    try {
      final date = DateTime.parse(apiDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return apiDate;
    }
  }

  String formatDateTimeForDisplay(String apiDateTime) {
    try {
      final dateTime = DateTime.parse(apiDateTime);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return apiDateTime;
    }
  }
}