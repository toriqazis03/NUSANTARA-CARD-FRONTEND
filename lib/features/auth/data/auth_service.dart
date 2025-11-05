import 'package:dartz/dartz.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/enhanced_local_storage.dart';
import 'change_password_request.dart';
import 'login_request.dart';
import 'login_response.dart';
import 'update_profile_request.dart';
import 'user_model.dart';

class AuthService {
  final ApiClient _apiClient;
  final EnhancedLocalStorage _localStorage;

  AuthService(this._apiClient, this._localStorage);

  Future<Either<Failure, LoginResponse>> login(LoginRequest request) async {
    try {
      final response = await _apiClient.post(
        AppConstants.loginEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        
        // Save token with expiration (default 24 hours from Laravel Sanctum)
        final expiresAt = DateTime.now().add(const Duration(hours: 24));
        await _localStorage.saveToken(loginResponse.data.token, expiresAt: expiresAt);
        await _localStorage.saveUserData(loginResponse.data.user.toJson());
        
        return Right(loginResponse);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Login failed',
          code: response.statusCode,
        ));
      }
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message, code: e.code));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }

  Future<Either<Failure, void>> logout() async {
    try {
      final token = await _localStorage.getToken();
      if (token != null) {
        // Call logout endpoint if token exists
        await _apiClient.post(
          AppConstants.logoutEndpoint,
        );
      }
      
      // Clear local storage regardless of API call result
      await _localStorage.clearUserData();
      
      return const Right(null);
    } catch (e) {
      // Even if logout API fails, clear local data
      await _localStorage.clearUserData();
      return const Right(null);
    }
  }

  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final userData = await _localStorage.getUserData();
      if (userData != null) {
        final user = User.fromJson(userData);
        return Right(user);
      } else {
        return const Left(CacheFailure(message: 'No user data found'));
      }
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }

  Future<Either<Failure, User>> refreshUserProfile() async {
    try {
      final response = await _apiClient.get(AppConstants.profileEndpoint);

      if (response.statusCode == 200) {
        final responseData = response.data;
        final user = User.fromJson(responseData['data'] as Map<String, dynamic>);
        await _localStorage.saveUserData(user.toJson());
        return Right(user);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to refresh profile',
          code: response.statusCode,
        ));
      }
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }

  Future<bool> isAuthenticated() async {
    try {
      return await _localStorage.isTokenValid();
    } catch (e) {
      return false;
    }
  }

  Future<Either<Failure, String>> refreshToken() async {
    try {
      final response = await _apiClient.post(AppConstants.refreshEndpoint);

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final newToken = data['token'] as String;
        
        // Save new token with expiration
        final expiresAt = DateTime.now().add(const Duration(hours: 24));
        await _localStorage.saveToken(newToken, expiresAt: expiresAt);
        
        return Right(newToken);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to refresh token',
          code: response.statusCode,
        ));
      }
    } on UnauthorizedException catch (e) {
      // Token is invalid, clear auth data
      await _localStorage.clearAllData();
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }

  Future<Duration?> getTimeUntilTokenExpires() async {
    try {
      return await _localStorage.getTimeUntilTokenExpires();
    } catch (e) {
      return null;
    }
  }

  Future<bool> shouldRefreshToken() async {
    try {
      final timeUntilExpiry = await getTimeUntilTokenExpires();
      if (timeUntilExpiry == null) return false;
      
      // Refresh if token expires in less than 10 minutes
      return timeUntilExpiry.inMinutes < 10;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearAuthData() async {
    try {
      await _localStorage.clearAllData();
    } catch (e) {
      // Ignore errors when clearing auth data
    }
  }

  Future<Either<Failure, User>> updateProfile(UpdateProfileRequest request) async {
    try {
      final response = await _apiClient.put(
        AppConstants.updateProfileEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        final user = User.fromJson(responseData['data'] as Map<String, dynamic>);
        
        // Update local storage with new user data
        await _localStorage.saveUserData(user.toJson());
        
        return Right(user);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to update profile',
          code: response.statusCode,
        ));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }

  Future<Either<Failure, void>> changePassword(ChangePasswordRequest request) async {
    try {
      final response = await _apiClient.put(
        AppConstants.changePasswordEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          message: response.data['message'] ?? 'Failed to change password',
          code: response.statusCode,
        ));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message, code: e.code));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, code: e.code));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(message: e.message, code: e.code));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString(), code: 0));
    }
  }
}