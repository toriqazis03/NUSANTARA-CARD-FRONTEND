import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../errors/exceptions.dart';
import 'database_helper.dart';

class EnhancedLocalStorage {
  SharedPreferences? _prefs;
  Timer? _tokenRefreshTimer;

  // Initialize storage
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await DatabaseHelper.database; // Initialize SQLite
      await _startTokenRefreshTimer();
    } catch (e) {
      throw const CacheException(
        message: 'Failed to initialize enhanced local storage',
        code: 500,
      );
    }
  }

  // Get SharedPreferences instance
  SharedPreferences get _preferences {
    if (_prefs == null) {
      throw const CacheException(
        message: 'Enhanced local storage not initialized. Call init() first.',
        code: 500,
      );
    }
    return _prefs!;
  }

  // Token Management with SQLite
  Future<void> saveToken(String token, {DateTime? expiresAt}) async {
    try {
      // Calculate expiration if not provided (default: 24 hours)
      expiresAt ??= DateTime.now().add(const Duration(hours: 24));
      
      await DatabaseHelper.saveAuthData(
        token: token,
        tokenType: 'Bearer',
        expiresAt: expiresAt,
      );
      
      // Also save to SharedPreferences for quick access
      await _preferences.setString(AppConstants.tokenKey, token);
      await _preferences.setString(
        '${AppConstants.tokenKey}_expires_at', 
        expiresAt.toIso8601String(),
      );
      
      print('Token saved successfully. Expires at: $expiresAt');
    } catch (e) {
      throw CacheException(
        message: 'Failed to save token: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<String?> getToken() async {
    try {
      // First check if token is valid
      final isValid = await DatabaseHelper.isTokenValid();
      if (!isValid) {
        print('Token is expired or invalid');
        await clearTokens();
        return null;
      }
      
      // Get from SQLite for most accurate data
      final authData = await DatabaseHelper.getAuthData();
      if (authData != null) {
        final token = authData['token'] as String;
        print('Token retrieved successfully');
        return token;
      }
      
      // Fallback to SharedPreferences
      return _preferences.getString(AppConstants.tokenKey);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get token: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<DateTime?> getTokenExpirationTime() async {
    try {
      final authData = await DatabaseHelper.getAuthData();
      if (authData != null) {
        return authData['expires_at'] as DateTime?;
      }
      
      // Fallback to SharedPreferences
      final expiresAtString = _preferences.getString('${AppConstants.tokenKey}_expires_at');
      if (expiresAtString != null) {
        return DateTime.parse(expiresAtString);
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> isTokenValid() async {
    try {
      return await DatabaseHelper.isTokenValid();
    } catch (e) {
      return false;
    }
  }

  Future<Duration?> getTimeUntilTokenExpires() async {
    try {
      final expiresAt = await getTokenExpirationTime();
      if (expiresAt == null) return null;
      
      final now = DateTime.now();
      final difference = expiresAt.difference(now);
      
      return difference.isNegative ? Duration.zero : difference;
    } catch (e) {
      return null;
    }
  }

  Future<void> clearTokens() async {
    try {
      await DatabaseHelper.clearAuthData();
      await _preferences.remove(AppConstants.tokenKey);
      await _preferences.remove('${AppConstants.tokenKey}_expires_at');
      print('Tokens cleared successfully');
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear tokens: ${e.toString()}',
        code: 500,
      );
    }
  }

  // User Data Management with SQLite
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      final userId = userData['id'] as int;
      await DatabaseHelper.saveUserData(userId, userData);
      
      // Also save to SharedPreferences for quick access
      final userJson = jsonEncode(userData);
      await _preferences.setString(AppConstants.userKey, userJson);
      
      print('User data saved successfully for user ID: $userId');
    } catch (e) {
      throw CacheException(
        message: 'Failed to save user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      // Get from SQLite for most accurate data
      final userData = await DatabaseHelper.getUserData();
      if (userData != null) {
        return userData;
      }
      
      // Fallback to SharedPreferences
      final userJson = _preferences.getString(AppConstants.userKey);
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
      
      return null;
    } catch (e) {
      throw CacheException(
        message: 'Failed to get user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<void> clearUserData() async {
    try {
      await DatabaseHelper.clearUserData();
      await _preferences.remove(AppConstants.userKey);
      print('User data cleared successfully');
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  // App Settings with SQLite
  Future<void> setFirstLaunch(bool isFirstLaunch) async {
    try {
      await DatabaseHelper.setSetting(AppConstants.firstLaunchKey, isFirstLaunch.toString());
      await _preferences.setBool(AppConstants.firstLaunchKey, isFirstLaunch);
    } catch (e) {
      throw CacheException(
        message: 'Failed to set first launch flag: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<bool> isFirstLaunch() async {
    try {
      final setting = await DatabaseHelper.getSetting(AppConstants.firstLaunchKey);
      if (setting != null) {
        return setting.toLowerCase() == 'true';
      }
      
      // Fallback to SharedPreferences
      return _preferences.getBool(AppConstants.firstLaunchKey) ?? true;
    } catch (e) {
      return true;
    }
  }

  Future<void> setTheme(String theme) async {
    try {
      await DatabaseHelper.setSetting(AppConstants.themeKey, theme);
      await _preferences.setString(AppConstants.themeKey, theme);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save theme: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<String?> getTheme() async {
    try {
      final theme = await DatabaseHelper.getSetting(AppConstants.themeKey);
      if (theme != null) {
        return theme;
      }
      
      // Fallback to SharedPreferences
      return _preferences.getString(AppConstants.themeKey);
    } catch (e) {
      return null;
    }
  }

  Future<void> setRememberMe(bool rememberMe) async {
    try {
      await DatabaseHelper.setSetting('remember_me', rememberMe.toString());
      await _preferences.setBool('remember_me', rememberMe);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save remember me setting: ${e.toString()}',
        code: 500,
      );
    }
  }

  Future<bool> getRememberMe() async {
    try {
      final setting = await DatabaseHelper.getSetting('remember_me');
      if (setting != null) {
        return setting.toLowerCase() == 'true';
      }
      
      // Fallback to SharedPreferences
      return _preferences.getBool('remember_me') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Token Refresh Timer
  Future<void> _startTokenRefreshTimer() async {
    try {
      _tokenRefreshTimer?.cancel();
      
      // Check token status every 5 minutes
      _tokenRefreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) async {
        await _checkAndRefreshToken();
      });
      
      print('Token refresh timer started');
    } catch (e) {
      print('Failed to start token refresh timer: $e');
    }
  }

  Future<void> _checkAndRefreshToken() async {
    try {
      final timeUntilExpiry = await getTimeUntilTokenExpires();
      if (timeUntilExpiry == null) return;
      
      // If token expires in less than 10 minutes, try to refresh
      if (timeUntilExpiry.inMinutes < 10) {
        print('Token expires in ${timeUntilExpiry.inMinutes} minutes. Attempting refresh...');
        
        // Here you would call your refresh token endpoint
        // For now, we'll just log this event
        // In real implementation, you'd call AuthService.refreshToken()
        
        // Example:
        // final authService = AuthService(apiClient, this);
        // await authService.refreshToken();
      }
    } catch (e) {
      print('Error checking token expiry: $e');
    }
  }

  void stopTokenRefreshTimer() {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = null;
    print('Token refresh timer stopped');
  }

  // Comprehensive clear all data
  Future<void> clearAllData() async {
    try {
      await DatabaseHelper.clearAllData();
      await _preferences.clear();
      stopTokenRefreshTimer();
      print('All data cleared successfully');
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear all data: ${e.toString()}',
        code: 500,
      );
    }
  }

  // Legacy SharedPreferences methods for compatibility
  Future<void> setString(String key, String value) async {
    try {
      await DatabaseHelper.setSetting(key, value);
      await _preferences.setString(key, value);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save string for key: $key',
        code: 500,
      );
    }
  }

  Future<String?> getString(String key) async {
    try {
      final value = await DatabaseHelper.getSetting(key);
      return value ?? _preferences.getString(key);
    } catch (e) {
      return _preferences.getString(key);
    }
  }

  Future<void> setBool(String key, bool value) async {
    try {
      await DatabaseHelper.setSetting(key, value.toString());
      await _preferences.setBool(key, value);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save bool for key: $key',
        code: 500,
      );
    }
  }

  Future<bool?> getBool(String key) async {
    try {
      final value = await DatabaseHelper.getSetting(key);
      if (value != null) {
        return value.toLowerCase() == 'true';
      }
      return _preferences.getBool(key);
    } catch (e) {
      return _preferences.getBool(key);
    }
  }

  Future<void> remove(String key) async {
    try {
      await DatabaseHelper.removeSetting(key);
      await _preferences.remove(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to remove key: $key',
        code: 500,
      );
    }
  }

  // Debug and monitoring
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final dbCounts = await DatabaseHelper.getTableCounts();
      final prefsKeys = _preferences.getKeys();
      
      return {
        'sqlite_auth_records': dbCounts['auth'] ?? 0,
        'sqlite_user_records': dbCounts['user'] ?? 0,
        'sqlite_settings_records': dbCounts['settings'] ?? 0,
        'shared_prefs_keys': prefsKeys.length,
        'token_valid': await isTokenValid(),
        'time_until_token_expires': (await getTimeUntilTokenExpires())?.inMinutes,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // Dispose resources
  Future<void> dispose() async {
    stopTokenRefreshTimer();
    await DatabaseHelper.closeDatabase();
  }
}