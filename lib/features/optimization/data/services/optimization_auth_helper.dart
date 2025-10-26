import '../../../../core/storage/enhanced_local_storage.dart';

class OptimizationAuthHelper {
  static final EnhancedLocalStorage _localStorage = EnhancedLocalStorage();

  static Future<String?> getToken() async {
    return await _localStorage.getToken();
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}