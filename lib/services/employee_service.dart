
import 'dart:convert';
import 'package:http/http.dart' as http;

import './api_config.dart';
import 'auth_service.dart';

class EmployeeService {
  static Future<List<Map<String, dynamic>>> getEmployees() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/api/employees');

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      final List data = result['data'];

      return data
          .map((employee) => Map<String, dynamic>.from(employee))
          .toList();
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil daftar karyawan',
    );
  }
}
