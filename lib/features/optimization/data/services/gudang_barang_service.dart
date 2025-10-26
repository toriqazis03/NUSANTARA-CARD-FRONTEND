import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../services/optimization_auth_helper.dart';

class GudangBarangService {
  final String baseUrl = AppConstants.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    return await OptimizationAuthHelper.getHeaders();
  }

  Future<List<Map<String, dynamic>>> getGudangList() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/gudang'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final gudangList = data['data']['data'] as List;
          return gudangList.map<Map<String, dynamic>>((gudang) => {
            'id': gudang['id'],
            'nama_gudang': gudang['nama_gudang'],
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching gudang: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getBarangList() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/barang'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final barangList = data['data']['data'] as List;
          return barangList.map<Map<String, dynamic>>((barang) => {
            'id': barang['id'],
            'nama_barang': barang['nama_barang'],
            'kode_barang': barang['kode_barang'],
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching barang: $e');
      return [];
    }
  }
}