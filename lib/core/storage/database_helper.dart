import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../errors/exceptions.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _databaseName = 'ncs_warehouse.db';
  static const int _databaseVersion = 1;

  // Table names
  static const String _authTable = 'auth_data';
  static const String _userTable = 'user_data';
  static const String _settingsTable = 'app_settings';

  // Auth table columns
  static const String _colId = 'id';
  static const String _colToken = 'token';
  static const String _colTokenType = 'token_type';
  static const String _colExpiresAt = 'expires_at';
  static const String _colCreatedAt = 'created_at';
  static const String _colUpdatedAt = 'updated_at';

  // User table columns
  static const String _colUserId = 'user_id';
  static const String _colUserData = 'user_data';

  // Settings table columns
  static const String _colKey = 'key';
  static const String _colValue = 'value';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Create auth table
    await db.execute('''
      CREATE TABLE $_authTable (
        $_colId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_colToken TEXT NOT NULL,
        $_colTokenType TEXT NOT NULL DEFAULT 'Bearer',
        $_colExpiresAt INTEGER,
        $_colCreatedAt INTEGER NOT NULL,
        $_colUpdatedAt INTEGER NOT NULL
      )
    ''');

    // Create user table
    await db.execute('''
      CREATE TABLE $_userTable (
        $_colId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_colUserId INTEGER NOT NULL,
        $_colUserData TEXT NOT NULL,
        $_colCreatedAt INTEGER NOT NULL,
        $_colUpdatedAt INTEGER NOT NULL
      )
    ''');

    // Create settings table
    await db.execute('''
      CREATE TABLE $_settingsTable (
        $_colId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_colKey TEXT UNIQUE NOT NULL,
        $_colValue TEXT,
        $_colCreatedAt INTEGER NOT NULL,
        $_colUpdatedAt INTEGER NOT NULL
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_auth_token ON $_authTable($_colToken)');
    await db.execute('CREATE INDEX idx_user_id ON $_userTable($_colUserId)');
    await db.execute('CREATE INDEX idx_settings_key ON $_settingsTable($_colKey)');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < newVersion) {
      // Add migration logic here
    }
  }

  // Auth Data Methods
  static Future<void> saveAuthData({
    required String token,
    required String tokenType,
    DateTime? expiresAt,
  }) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;
      
      // Clear existing auth data
      await db.delete(_authTable);
      
      // Insert new auth data
      await db.insert(_authTable, {
        _colToken: token,
        _colTokenType: tokenType,
        _colExpiresAt: expiresAt?.millisecondsSinceEpoch,
        _colCreatedAt: now,
        _colUpdatedAt: now,
      });
    } catch (e) {
      throw CacheException(
        message: 'Failed to save auth data: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<Map<String, dynamic>?> getAuthData() async {
    try {
      final db = await database;
      final results = await db.query(
        _authTable,
        orderBy: '$_colCreatedAt DESC',
        limit: 1,
      );
      
      if (results.isNotEmpty) {
        final authData = results.first;
        return {
          'token': authData[_colToken] as String,
          'token_type': authData[_colTokenType] as String,
          'expires_at': authData[_colExpiresAt] != null 
              ? DateTime.fromMillisecondsSinceEpoch(authData[_colExpiresAt] as int)
              : null,
          'created_at': DateTime.fromMillisecondsSinceEpoch(authData[_colCreatedAt] as int),
          'updated_at': DateTime.fromMillisecondsSinceEpoch(authData[_colUpdatedAt] as int),
        };
      }
      return null;
    } catch (e) {
      throw CacheException(
        message: 'Failed to get auth data: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<bool> isTokenValid() async {
    try {
      final authData = await getAuthData();
      if (authData == null) return false;
      
      final expiresAt = authData['expires_at'] as DateTime?;
      if (expiresAt == null) return true; // No expiration set
      
      // Check if token expires in next 5 minutes (buffer for refresh)
      final now = DateTime.now();
      final buffer = const Duration(minutes: 5);
      
      return expiresAt.isAfter(now.add(buffer));
    } catch (e) {
      return false;
    }
  }

  static Future<void> clearAuthData() async {
    try {
      final db = await database;
      await db.delete(_authTable);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear auth data: ${e.toString()}',
        code: 500,
      );
    }
  }

  // User Data Methods
  static Future<void> saveUserData(int userId, Map<String, dynamic> userData) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;
      
      // Clear existing user data
      await db.delete(_userTable, where: '$_colUserId = ?', whereArgs: [userId]);
      
      // Insert new user data
      await db.insert(_userTable, {
        _colUserId: userId,
        _colUserData: jsonEncode(userData),
        _colCreatedAt: now,
        _colUpdatedAt: now,
      });
    } catch (e) {
      throw CacheException(
        message: 'Failed to save user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      final db = await database;
      final results = await db.query(
        _userTable,
        orderBy: '$_colCreatedAt DESC',
        limit: 1,
      );
      
      if (results.isNotEmpty) {
        final userDataJson = results.first[_colUserData] as String;
        return jsonDecode(userDataJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      throw CacheException(
        message: 'Failed to get user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<void> clearUserData() async {
    try {
      final db = await database;
      await db.delete(_userTable);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear user data: ${e.toString()}',
        code: 500,
      );
    }
  }

  // Settings Methods
  static Future<void> setSetting(String key, String value) async {
    try {
      final db = await database;
      final now = DateTime.now().millisecondsSinceEpoch;
      
      await db.insert(
        _settingsTable,
        {
          _colKey: key,
          _colValue: value,
          _colCreatedAt: now,
          _colUpdatedAt: now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw CacheException(
        message: 'Failed to save setting: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<String?> getSetting(String key) async {
    try {
      final db = await database;
      final results = await db.query(
        _settingsTable,
        where: '$_colKey = ?',
        whereArgs: [key],
        limit: 1,
      );
      
      if (results.isNotEmpty) {
        return results.first[_colValue] as String?;
      }
      return null;
    } catch (e) {
      throw CacheException(
        message: 'Failed to get setting: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<void> removeSetting(String key) async {
    try {
      final db = await database;
      await db.delete(_settingsTable, where: '$_colKey = ?', whereArgs: [key]);
    } catch (e) {
      throw CacheException(
        message: 'Failed to remove setting: ${e.toString()}',
        code: 500,
      );
    }
  }

  // Utility Methods
  static Future<void> clearAllData() async {
    try {
      final db = await database;
      await db.delete(_authTable);
      await db.delete(_userTable);
      await db.delete(_settingsTable);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear all data: ${e.toString()}',
        code: 500,
      );
    }
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // Debug Methods
  static Future<void> printDatabasePath() async {
    String path = join(await getDatabasesPath(), _databaseName);
    print('Database path: $path');
  }

  static Future<Map<String, int>> getTableCounts() async {
    try {
      final db = await database;
      
      final authCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM $_authTable'),
      ) ?? 0;
      
      final userCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM $_userTable'),
      ) ?? 0;
      
      final settingsCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM $_settingsTable'),
      ) ?? 0;
      
      return {
        'auth': authCount,
        'user': userCount,
        'settings': settingsCount,
      };
    } catch (e) {
      return {};
    }
  }
}