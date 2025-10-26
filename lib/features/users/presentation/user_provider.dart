import 'package:flutter/foundation.dart';

import '../../auth/data/user_model.dart';
import '../data/user_request.dart';
import '../data/user_service.dart';
import '../data/user_stats.dart';

enum UserManagementState {
  initial,
  loading,
  loaded,
  error,
}

class UserProvider extends ChangeNotifier {
  final UserService _userService;

  UserProvider(this._userService);

  // State
  UserManagementState _state = UserManagementState.initial;
  String? _errorMessage;
  
  // Users List
  List<User> _users = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _hasMorePages = false;
  
  // Filters
  String? _searchQuery;
  String? _selectedRole;
  
  // Stats
  UserStats? _userStats;
  List<RoleOption> _roles = [];
  
  // Loading states for individual operations
  bool _isCreatingUser = false;
  bool _isUpdatingUser = false;
  bool _isDeletingUser = false;
  bool _isTogglingStatus = false;
  Set<int> _loadingUserIds = {};

  // Getters
  UserManagementState get state => _state;
  String? get errorMessage => _errorMessage;
  List<User> get users => _users;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  bool get hasMorePages => _hasMorePages;
  String? get searchQuery => _searchQuery;
  String? get selectedRole => _selectedRole;
  UserStats? get userStats => _userStats;
  List<RoleOption> get roles => _roles;
  bool get isCreatingUser => _isCreatingUser;
  bool get isUpdatingUser => _isUpdatingUser;
  bool get isDeletingUser => _isDeletingUser;
  bool get isTogglingStatus => _isTogglingStatus;
  
  bool isUserLoading(int userId) => _loadingUserIds.contains(userId);
  
  // Pagination info for UI
  Map<String, dynamic>? get paginationInfo {
    if (_total == 0) return null;
    return {
      'currentPage': _currentPage,
      'lastPage': _lastPage,
      'total': _total,
      'hasMorePages': _hasMorePages,
      'hasPreviousPages': _currentPage > 1,
    };
  }

  // Initialize data
  Future<void> initialize() async {
    await Future.wait([
      loadUsers(),
      loadRoles(),
      loadStats(),
    ]);
  }

  // Load users with pagination and filters
  Future<void> loadUsers({
    int page = 1,
    bool refresh = false,
  }) async {
    if (page == 1) {
      _setState(UserManagementState.loading);
      if (refresh) {
        _users.clear();
        _currentPage = 1;
      }
    }

    final result = await _userService.getUsers(
      page: page,
      search: _searchQuery,
      role: _selectedRole,
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(UserManagementState.error);
      },
      (response) {
        if (page == 1) {
          _users = response.data.data;
        } else {
          _users.addAll(response.data.data);
        }
        
        _currentPage = response.data.currentPage;
        _lastPage = response.data.lastPage;
        _total = response.data.total;
        _hasMorePages = _currentPage < _lastPage;
        
        _setState(UserManagementState.loaded);
      },
    );
  }

  // Load more users (pagination)
  Future<void> loadMoreUsers() async {
    if (_hasMorePages && _state != UserManagementState.loading) {
      await loadUsers(page: _currentPage + 1);
    }
  }

  // Navigate to specific page
  Future<void> goToPage(int page) async {
    if (page >= 1 && page <= _lastPage && page != _currentPage) {
      await loadUsers(page: page, refresh: true);
    }
  }

  // Navigate to next page
  Future<void> nextPage() async {
    if (_hasMorePages) {
      await goToPage(_currentPage + 1);
    }
  }

  // Navigate to previous page  
  Future<void> previousPage() async {
    if (_currentPage > 1) {
      await goToPage(_currentPage - 1);
    }
  }

  // Search users
  Future<void> searchUsers(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    await loadUsers(refresh: true);
  }

  // Filter by role
  Future<void> filterByRole(String? role) async {
    _selectedRole = role;
    await loadUsers(refresh: true);
  }

  // Clear filters
  Future<void> clearFilters() async {
    _searchQuery = null;
    _selectedRole = null;
    await loadUsers(refresh: true);
  }

  // Create user
  Future<bool> createUser(CreateUserRequest request) async {
    _isCreatingUser = true;
    notifyListeners();

    final result = await _userService.createUser(request);
    
    _isCreatingUser = false;
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Refresh the list to include new user
        loadUsers(refresh: true);
        return true;
      },
    );
  }

  // Update user
  Future<bool> updateUser(int id, UpdateUserRequest request) async {
    _isUpdatingUser = true;
    _loadingUserIds.add(id);
    notifyListeners();

    final result = await _userService.updateUser(id, request);
    
    _isUpdatingUser = false;
    _loadingUserIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Update user in the list
        final userIndex = _users.indexWhere((user) => user.id == id);
        if (userIndex != -1) {
          _users[userIndex] = response.data;
          notifyListeners();
        }
        return true;
      },
    );
  }

  // Delete user
  Future<bool> deleteUser(int id) async {
    _isDeletingUser = true;
    _loadingUserIds.add(id);
    notifyListeners();

    final result = await _userService.deleteUser(id);
    
    _isDeletingUser = false;
    _loadingUserIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (success) {
        // Remove user from the list
        _users.removeWhere((user) => user.id == id);
        _total = _total - 1;
        notifyListeners();
        return true;
      },
    );
  }

  // Toggle user status
  Future<bool> toggleUserStatus(int id) async {
    _isTogglingStatus = true;
    _loadingUserIds.add(id);
    notifyListeners();

    final result = await _userService.toggleUserStatus(id);
    
    _isTogglingStatus = false;
    _loadingUserIds.remove(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (response) {
        // Update user in the list
        final userIndex = _users.indexWhere((user) => user.id == id);
        if (userIndex != -1) {
          _users[userIndex] = response.data;
          notifyListeners();
        }
        return true;
      },
    );
  }

  // Load user statistics
  Future<void> loadStats() async {
    final result = await _userService.getUserStats();
    
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (response) {
        _userStats = response.data;
        notifyListeners();
      },
    );
  }

  // Load available roles
  Future<void> loadRoles() async {
    final result = await _userService.getRoles();
    
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (response) {
        _roles = response.data;
        notifyListeners();
      },
    );
  }

  // Get user by id
  User? getUserById(int id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Private methods
  void _setState(UserManagementState state) {
    _state = state;
    notifyListeners();
  }
}