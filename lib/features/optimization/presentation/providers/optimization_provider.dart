import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/models/optimization_algorithm.dart';
import '../../data/models/optimization_log.dart';
import '../../data/models/warehouse_state.dart';
import '../../data/services/optimization_service.dart';

class OptimizationProvider with ChangeNotifier {
  final OptimizationService _optimizationService = OptimizationService();

  // Loading states
  bool _isLoading = false;
  bool _isRunningOptimization = false;
  bool _isLoadingWarehouseState = false;
  bool _isLoadingAlgorithms = false;

  // Data
  OptimizationLog? _currentOptimization;
  WarehouseState? _warehouseState;
  List<OptimizationAlgorithm> _algorithms = [];
  
  // Optimization tracking
  Timer? _statusTimer;
  
  // Error handling
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isRunningOptimization => _isRunningOptimization;
  bool get isLoadingWarehouseState => _isLoadingWarehouseState;
  bool get isLoadingAlgorithms => _isLoadingAlgorithms;
  OptimizationLog? get currentOptimization => _currentOptimization;
  WarehouseState? get warehouseState => _warehouseState;
  List<OptimizationAlgorithm> get algorithms => _algorithms;
  String? get errorMessage => _errorMessage;

  bool get hasRunningOptimization => 
    _currentOptimization != null && 
    (_currentOptimization!.status == 'sedang_berjalan' || _currentOptimization!.status == 'running');

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Load warehouse state
  Future<void> loadWarehouseState() async {
    _isLoadingWarehouseState = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _warehouseState = await _optimizationService.getWarehouseState();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingWarehouseState = false;
      notifyListeners();
    }
  }

  // Load algorithms
  Future<void> loadAlgorithms() async {
    _isLoadingAlgorithms = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _algorithms = await _optimizationService.getAlgorithms();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingAlgorithms = false;
      notifyListeners();
    }
  }

  // Start Simulated Annealing optimization
  Future<bool> startSimulatedAnnealing({
    double? temperatureInitial,
    double? temperatureFinal,
    double? coolingRate,
    int? maxIterations,
    String? targetOptimasi,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentOptimization = await _optimizationService.startSimulatedAnnealing(
        temperatureInitial: temperatureInitial,
        temperatureFinal: temperatureFinal,
        coolingRate: coolingRate,
        maxIterations: maxIterations,
        targetOptimasi: targetOptimasi,
      );
      
      _isRunningOptimization = true;
      _startStatusTracking();
      
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Start status tracking
  void _startStatusTracking() {
    if (_currentOptimization == null) return;
    
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateOptimizationStatus();
    });
  }

  // Update optimization status
  Future<void> _updateOptimizationStatus() async {
    if (_currentOptimization == null) return;

    try {
      final updatedOptimization = await _optimizationService.getOptimizationStatus(
        _currentOptimization!.id,
      );
      
      _currentOptimization = updatedOptimization;
      
      // Stop tracking if optimization is completed
      if (_currentOptimization!.status == 'selesai' || 
          _currentOptimization!.status == 'completed' ||
          _currentOptimization!.status == 'failed' ||
          _currentOptimization!.status == 'error') {
        _isRunningOptimization = false;
        _statusTimer?.cancel();
      }
      
      notifyListeners();
    } catch (e) {
      // Don't update error message for status polling failures
      print('Failed to update optimization status: $e');
    }
  }

  // Manually refresh optimization status
  Future<void> refreshOptimizationStatus() async {
    if (_currentOptimization == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      _currentOptimization = await _optimizationService.getOptimizationStatus(
        _currentOptimization!.id,
      );
      
      // Update running state
      _isRunningOptimization = _currentOptimization!.status == 'sedang_berjalan' || 
                              _currentOptimization!.status == 'running';
      
      if (_isRunningOptimization && _statusTimer == null) {
        _startStatusTracking();
      } else if (!_isRunningOptimization) {
        _statusTimer?.cancel();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load optimization by ID
  Future<void> loadOptimization(int logOptimasiId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentOptimization = await _optimizationService.getOptimizationStatus(logOptimasiId);
      
      // Update running state
      _isRunningOptimization = _currentOptimization!.status == 'sedang_berjalan' || 
                              _currentOptimization!.status == 'running';
      
      if (_isRunningOptimization) {
        _startStatusTracking();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear current optimization
  void clearOptimization() {
    _currentOptimization = null;
    _isRunningOptimization = false;
    _statusTimer?.cancel();
    notifyListeners();
  }

  // Get optimization efficiency
  double getOptimizationEfficiency() {
    if (_warehouseState == null) return 0.0;
    return _warehouseState!.capacityUtilization;
  }

  // Get time remaining estimate
  Duration? getTimeRemaining() {
    if (_currentOptimization == null || !_isRunningOptimization) return null;
    
    final startTime = DateTime.tryParse(_currentOptimization!.waktuMulai);
    if (startTime == null) return null;
    
    final elapsed = DateTime.now().difference(startTime);
    final estimatedTotal = Duration(seconds: _currentOptimization!.estimasiWaktu);
    
    if (elapsed >= estimatedTotal) return Duration.zero;
    return estimatedTotal - elapsed;
  }

  // Run simulated annealing optimization
  Future<bool> runOptimization({
    List<int>? gudangIds,
    List<int>? barangIds,
    String? prioritasOptimasi = 'balanced',
    double? targetUtilisasi = 95.0,
    String? keterangan,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentOptimization = await _optimizationService.runSimulatedAnnealing(
        gudangIds: gudangIds,
        barangIds: barangIds,
        prioritasOptimasi: prioritasOptimasi,
        targetUtilisasi: targetUtilisasi,
        keterangan: keterangan,
      );
      
      // Since it's synchronous, it should be completed
      _isRunningOptimization = false;
      
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load optimization logs with filtering
  List<OptimizationLog> _optimizationLogs = [];
  Map<String, dynamic>? _logsPagination;
  bool _isLoadingLogs = false;

  List<OptimizationLog> get optimizationLogs => _optimizationLogs;
  Map<String, dynamic>? get logsPagination => _logsPagination;
  bool get isLoadingLogs => _isLoadingLogs;

  Future<void> loadOptimizationLogs({
    int page = 1,
    int perPage = 10,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    _isLoadingLogs = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _optimizationService.getOptimizationLogs(
        page: page,
        perPage: perPage,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );
      
      if (page == 1) {
        _optimizationLogs = result['logs'];
      } else {
        _optimizationLogs.addAll(result['logs']);
      }
      
      _logsPagination = result['pagination'];
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingLogs = false;
      notifyListeners();
    }
  }

  // Get optimization statistics
  Map<String, dynamic>? _statistics;
  bool _isLoadingStatistics = false;

  Map<String, dynamic>? get statistics => _statistics;
  bool get isLoadingStatistics => _isLoadingStatistics;

  Future<void> loadOptimizationStatistics({
    String? startDate,
    String? endDate,
  }) async {
    _isLoadingStatistics = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _statistics = await _optimizationService.getOptimizationStatistics(
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingStatistics = false;
      notifyListeners();
    }
  }

  // Cancel running optimization
  Future<bool> cancelOptimization() async {
    if (_currentOptimization == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _optimizationService.cancelOptimization(
        _currentOptimization!.id,
      );
      
      if (success) {
        _isRunningOptimization = false;
        _statusTimer?.cancel();
        await refreshOptimizationStatus();
      }
      
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear logs
  void clearLogs() {
    _optimizationLogs.clear();
    _logsPagination = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }
}