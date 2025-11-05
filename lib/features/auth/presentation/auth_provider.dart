import 'package:flutter/foundation.dart';

import '../../../core/errors/failures.dart';
import '../data/auth_service.dart';
import '../data/change_password_request.dart';
import '../data/login_request.dart';
import '../data/update_profile_request.dart';
import '../data/user_model.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider(this._authService) {
    _checkAuthStatus();
  }

  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;
  bool _rememberMe = false;

  // Getters
  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isAuthenticated => _state == AuthState.authenticated && _user != null;
  bool get isLoading => _state == AuthState.loading;

  // Set remember me
  void setRememberMe(bool value) {
    if (_rememberMe != value) {
      _rememberMe = value;
      // Don't call notifyListeners() here to avoid unnecessary rebuilds
      // The UI will handle its own state for the checkbox
    }
  }

  // Check initial auth status
  Future<void> _checkAuthStatus() async {
    _setState(AuthState.loading);
    
    final isAuth = await _authService.isAuthenticated();
    if (isAuth) {
      final userResult = await _authService.getCurrentUser();
      userResult.fold(
        (failure) {
          _setState(AuthState.unauthenticated);
          _errorMessage = failure.message;
        },
        (user) {
          _user = user;
          _setState(AuthState.authenticated);
        },
      );
    } else {
      _setState(AuthState.unauthenticated);
    }
  }

  // Login
  Future<void> login(String email, String password) async {
    _setState(AuthState.loading);
    _clearError();

    final loginRequest = LoginRequest(
      email: email,
      password: password,
      rememberMe: _rememberMe,
    );

    final result = await _authService.login(loginRequest);
    
    result.fold(
      (failure) {
        _setState(AuthState.error);
        _errorMessage = failure.message;
      },
      (loginResponse) {
        _user = loginResponse.data.user;
        _setState(AuthState.authenticated);
      },
    );
  }

  // Logout
  Future<void> logout() async {
    _setState(AuthState.loading);
    
    await _authService.logout();
    
    _user = null;
    _setState(AuthState.unauthenticated);
    _clearError();
  }

  // Refresh user profile
  Future<void> refreshProfile() async {
    if (!isAuthenticated) return;
    
    final result = await _authService.refreshUserProfile();
    
    result.fold(
      (failure) {
        if (failure is UnauthorizedFailure || failure is TokenExpiredFailure) {
          // Token expired, logout user
          logout();
        } else {
          _errorMessage = failure.message;
          notifyListeners();
        }
      },
      (user) {
        _user = user;
        notifyListeners();
      },
    );
  }

  // Clear error
  void clearError() {
    _clearError();
    notifyListeners();
  }

  // Private methods
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Auto logout when token expires
  void handleTokenExpired() {
    logout();
  }

  // Update user data
  void updateUser(User updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Update profile
  Future<bool> updateProfile(UpdateProfileRequest request) async {
    _setState(AuthState.loading);
    _clearError();

    final result = await _authService.updateProfile(request);
    
    return result.fold(
      (failure) {
        // For update profile, don't change to error state that might trigger logout
        // Keep authenticated state and just show error
        _errorMessage = failure.message;
        _setState(AuthState.authenticated);
        return false;
      },
      (user) {
        _user = user;
        _setState(AuthState.authenticated);
        return true;
      },
    );
  }

  // Change password
  Future<bool> changePassword(ChangePasswordRequest request) async {
    _setState(AuthState.loading);
    _clearError();

    final result = await _authService.changePassword(request);
    
    return result.fold(
      (failure) {
        // For change password, don't change to error state that might trigger logout
        // Keep authenticated state and just show error
        _errorMessage = failure.message;
        _setState(AuthState.authenticated);
        return false;
      },
      (_) {
        // Password changed successfully, maintain authenticated state
        _setState(AuthState.authenticated);
        return true;
      },
    );
  }
}