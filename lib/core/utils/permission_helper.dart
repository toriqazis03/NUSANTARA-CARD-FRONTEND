import 'package:flutter/services.dart';

class PermissionHelper {
  static const MethodChannel _channel = MethodChannel('permission_helper');

  static Future<bool> requestBluetoothPermissions() async {
    try {
      final bool granted = await _channel.invokeMethod('requestBluetoothPermissions');
      return granted;
    } on PlatformException catch (e) {
      print('Error requesting bluetooth permissions: $e');
      return false;
    }
  }

  static Future<bool> checkBluetoothPermissions() async {
    try {
      final bool granted = await _channel.invokeMethod('checkBluetoothPermissions');
      return granted;
    } on PlatformException catch (e) {
      print('Error checking bluetooth permissions: $e');
      return false;
    }
  }
}