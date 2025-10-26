import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class LocalStorage {
  SharedPreferences? _prefs;

  // Initialize SharedPreferences
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      throw const CacheException(
        message: 'Failed to initialize local storage',
        code: 500,
      );
    }
  }

  // Get SharedPreferences instance
  SharedPreferences get _preferences {
    if (_prefs == null) {
      throw const CacheException(
        message: 'Local storage not initialized. Call init() first.',
        code: 500,
      );
    }
    return _prefs!;
  }

  // Token Management
  Future<void> saveToken(String token) async {
    try {
      await _preferences.setString(AppConstants.tokenKey, token);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to save token',
        code: 500,
      );
    }
  }

  Future<String?> getToken() async {
    try {
      return _preferences.getString(AppConstants.tokenKey);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to get token',
        code: 500,
      );
    }
  }

  Future<void> saveRefreshToken(String refreshToken) async {
    try {
      await _preferences.setString(AppConstants.refreshTokenKey, refreshToken);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to save refresh token',
        code: 500,
      );
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      return _preferences.getString(AppConstants.refreshTokenKey);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to get refresh token',
        code: 500,
      );
    }
  }

  Future<void> removeTokens() async {
    try {
      await _preferences.remove(AppConstants.tokenKey);
      await _preferences.remove(AppConstants.refreshTokenKey);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to remove tokens',
        code: 500,
      );
    }
  }

  // User Data Management
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      final userJson = jsonEncode(userData);
      await _preferences.setString(AppConstants.userKey, userJson);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to save user data',
        code: 500,
      );
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final userJson = _preferences.getString(AppConstants.userKey);
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      throw const CacheException(
        message: 'Failed to get user data',
        code: 500,
      );
    }
  }

  Future<void> removeUserData() async {
    try {
      await _preferences.remove(AppConstants.userKey);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to remove user data',
        code: 500,
      );
    }
  }

  // App Settings
  Future<void> setFirstLaunch(bool isFirstLaunch) async {
    try {
      await _preferences.setBool(AppConstants.firstLaunchKey, isFirstLaunch);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to set first launch flag',
        code: 500,
      );
    }
  }

  Future<bool> isFirstLaunch() async {
    try {
      return _preferences.getBool(AppConstants.firstLaunchKey) ?? true;
    } catch (e) {
      throw const CacheException(
        message: 'Failed to get first launch flag',
        code: 500,
      );
    }
  }

  Future<void> setTheme(String theme) async {
    try {
      await _preferences.setString(AppConstants.themeKey, theme);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to save theme',
        code: 500,
      );
    }
  }

  Future<String?> getTheme() async {
    try {
      return _preferences.getString(AppConstants.themeKey);
    } catch (e) {
      throw const CacheException(
        message: 'Failed to get theme',
        code: 500,
      );
    }
  }

  // Generic Methods
  Future<void> setString(String key, String value) async {
    try {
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
      return _preferences.getString(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get string for key: $key',
        code: 500,
      );
    }
  }

  Future<void> setInt(String key, int value) async {
    try {
      await _preferences.setInt(key, value);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save int for key: $key',
        code: 500,
      );
    }
  }

  Future<int?> getInt(String key) async {
    try {
      return _preferences.getInt(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get int for key: $key',
        code: 500,
      );
    }
  }

  Future<void> setBool(String key, bool value) async {
    try {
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
      return _preferences.getBool(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get bool for key: $key',
        code: 500,
      );
    }
  }

  Future<void> setDouble(String key, double value) async {
    try {
      await _preferences.setDouble(key, value);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save double for key: $key',
        code: 500,
      );
    }
  }

  Future<double?> getDouble(String key) async {
    try {
      return _preferences.getDouble(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get double for key: $key',
        code: 500,
      );
    }
  }

  Future<void> setStringList(String key, List<String> value) async {
    try {
      await _preferences.setStringList(key, value);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save string list for key: $key',
        code: 500,
      );
    }
  }

  Future<List<String>?> getStringList(String key) async {
    try {
      return _preferences.getStringList(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get string list for key: $key',
        code: 500,
      );
    }
  }

  Future<void> remove(String key) async {
    try {
      await _preferences.remove(key);
    } catch (e) {
      throw CacheException(
        message: 'Failed to remove key: $key',
        code: 500,
      );
    }
  }

  Future<void> clear() async {
    try {
      await _preferences.clear();
    } catch (e) {
      throw const CacheException(
        message: 'Failed to clear storage',
        code: 500,
      );
    }
  }

  Future<void> clearUserData() async {
    try {
      await removeTokens();
      await removeUserData();
    } catch (e) {
      throw const CacheException(
        message: 'Failed to clear user data',
        code: 500,
      );
    }
  }

  bool containsKey(String key) {
    try {
      return _preferences.containsKey(key);
    } catch (e) {
      return false;
    }
  }

  Set<String> getKeys() {
    try {
      return _preferences.getKeys();
    } catch (e) {
      return <String>{};
    }
  }
}