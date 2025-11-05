import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import '../storage/enhanced_local_storage.dart';

class ApiClient {
  late final Dio _dio;
  final EnhancedLocalStorage _localStorage;

  ApiClient(this._localStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        sendTimeout: const Duration(milliseconds: AppConstants.sendTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    // Request Interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token to requests
          final token = await _localStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Log request details in debug mode
          print('REQUEST[${options.method}] => PATH: ${options.path}');
          print('DATA: ${options.data}');
          print('HEADERS: ${options.headers}');

          handler.next(options);
        },
        onResponse: (response, handler) {
          // Log response details in debug mode
          print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
          
          // Smart logging for large data
          if (response.data is Map<String, dynamic>) {
            final data = Map<String, dynamic>.from(response.data);
            
            // Check if contains large base64 data and truncate for logging
            if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
              final innerData = Map<String, dynamic>.from(data['data']);
              
              if (innerData.containsKey('qr_code') && innerData['qr_code'] is String) {
                final qrCode = innerData['qr_code'] as String;
                if (qrCode.length > 100) {
                  innerData['qr_code'] = '${qrCode.substring(0, 50)}...[${qrCode.length} chars total]';
                }
              }
              
              data['data'] = innerData;
            }
            
            print('DATA: $data');
          } else {
            print('DATA: ${response.data}');
          }

          handler.next(response);
        },
        onError: (error, handler) async {
          // Handle specific error cases
          if (error.response?.statusCode == 401) {
            // Check if this is a refresh token request to avoid infinite loop
            if (error.requestOptions.path == AppConstants.refreshEndpoint) {
              // Refresh token endpoint failed, clear auth data
              await _localStorage.clearAllData();
              handler.next(error);
              return;
            }
            
            // For other 401 errors, try to refresh token
            final refreshed = await _attemptTokenRefresh();
            if (refreshed) {
              // Retry the original request with new token
              final options = error.requestOptions;
              final newToken = await _localStorage.getToken();
              if (newToken != null) {
                options.headers['Authorization'] = 'Bearer $newToken';
              }
              
              try {
                final response = await _dio.fetch(options);
                handler.resolve(response);
                return;
              } catch (e) {
                // If retry fails, proceed with original error
              }
            }
            
            // If refresh failed and this isn't a profile update, clear auth data
            // For profile updates, let the AuthProvider handle the error
            if (!error.requestOptions.path.contains('/auth/update-profile') &&
                !error.requestOptions.path.contains('/auth/change-password')) {
              await _localStorage.clearAllData();
            }
          }

          // Log error details in debug mode
          print('ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
          print('MESSAGE: ${error.message}');
          print('DATA: ${error.response?.data}');

          handler.next(error);
        },
      ),
    );
  }

  Future<bool> _attemptTokenRefresh() async {
    try {
      print('Attempting to refresh token...');
      
      // Check if we should refresh token
      final timeUntilExpiry = await _localStorage.getTimeUntilTokenExpires();
      if (timeUntilExpiry == null) {
        print('No token expiry information available');
        return false;
      }

      final response = await _dio.post(
        AppConstants.refreshEndpoint,
        options: Options(
          // Don't use interceptors for refresh request to avoid infinite loop
          extra: {'skipAuthInterceptor': true},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as Map<String, dynamic>;
        final newToken = data['token'] as String;
        
        // Save new token with expiration
        final expiresAt = DateTime.now().add(const Duration(hours: 24));
        await _localStorage.saveToken(newToken, expiresAt: expiresAt);
        
        print('Token refreshed successfully');
        return true;
      }
      
      print('Token refresh failed: ${response.statusCode}');
      return false;
    } catch (e) {
      print('Token refresh error: $e');
      return false;
    }
  }

  // GET Request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // POST Request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // PUT Request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // DELETE Request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // PATCH Request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Error Handler
  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException(
          message: 'Request timeout. Please check your internet connection.',
          code: 408,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? 
                       error.response?.statusMessage ?? 
                       'An error occurred';

        switch (statusCode) {
          case 400:
            return ValidationException(message: message, code: statusCode);
          case 401:
            return UnauthorizedException(message: message, code: statusCode);
          case 403:
            return AuthenticationException(message: message, code: statusCode);
          case 404:
            return ServerException(message: 'Resource not found', code: statusCode);
          case 500:
          case 502:
          case 503:
            return ServerException(message: 'Server error. Please try again later.', code: statusCode);
          default:
            return ServerException(message: message, code: statusCode);
        }

      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please check your network.',
          code: 0,
        );

      case DioExceptionType.cancel:
        return const AppException(
          message: 'Request was cancelled',
          code: 0,
        );

      default:
        return UnknownException(
          message: error.message ?? 'An unknown error occurred',
          code: 0,
        );
    }
  }

  // Update base URL (if needed)
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  // Add custom header
  void addHeader(String key, String value) {
    _dio.options.headers[key] = value;
  }

  // Remove header
  void removeHeader(String key) {
    _dio.options.headers.remove(key);
  }

  // Clear all custom headers
  void clearHeaders() {
    _dio.options.headers.clear();
    _dio.options.headers.addAll({
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });
  }
}