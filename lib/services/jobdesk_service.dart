
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_config.dart';

class JobdeskService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<List<dynamic>> getJobdesks({
    required String employeeType,
  }) async {
    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/jobdesk',
      ).replace(
        queryParameters: {
          'employee_type': employeeType,
          'is_active': '1',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final Map<String, dynamic> result =
          jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw Exception(
          result['message'] ?? 'Gagal mengambil daftar Jobdesk.',
        );
      }

      final data = result['data'];

      if (data is! List) {
        throw Exception('Format data Jobdesk tidak valid.');
      }

      return data;
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Tidak dapat terhubung ke server.');
    }
  }
}
