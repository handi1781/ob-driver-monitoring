
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';

class ActivityHistoryService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  // =========================================================
  // AMBIL DAFTAR AKTIVITAS
  // =========================================================

  static Future<Map<String, dynamic>> getActivities({
    DateTime? date,
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      final queryParameters = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (date != null) {
        final year = date.year.toString().padLeft(4, '0');
        final month = date.month.toString().padLeft(2, '0');
        final day = date.day.toString().padLeft(2, '0');

        queryParameters['date'] = '$year-$month-$day';
      }

      if (status != null &&
          status.isNotEmpty &&
          status != 'ALL') {
        queryParameters['status'] = status;
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/activities',
      ).replace(queryParameters: queryParameters);

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format respons server tidak valid.');
      }

      if (response.statusCode != 200 ||
          decoded['success'] != true) {
        throw Exception(
          decoded['message'] ??
              'Gagal mengambil riwayat aktivitas.',
        );
      }

      if (decoded['data'] is! List) {
        throw Exception('Data riwayat aktivitas tidak valid.');
      }

      return decoded;
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  // =========================================================
  // AMBIL DETAIL AKTIVITAS TERMASUK FOTO
  // =========================================================

  static Future<Map<String, dynamic>> getActivityDetail(
    int submissionId,
  ) async {
    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/activities/$submissionId',
      );

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format respons detail tidak valid.');
      }

      if (response.statusCode != 200 ||
          decoded['success'] != true) {
        throw Exception(
          decoded['message'] ??
              'Gagal mengambil detail aktivitas.',
        );
      }

      if (decoded['data'] is! Map<String, dynamic>) {
        throw Exception('Data detail aktivitas tidak valid.');
      }

      return Map<String, dynamic>.from(decoded['data']);
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat mengambil detail aktivitas. Periksa koneksi internet.',
      );
    }
  }
}
