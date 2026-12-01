
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';

class ActivityApprovalService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<String> _getToken() async {
    final token = await _storage.read(key: 'auth_token');

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return token;
  }

  // =========================================================
  // DAFTAR AKTIVITAS MENUNGGU PERSETUJUAN
  // =========================================================

  static Future<Map<String, dynamic>> getPendingActivities({
    int page = 1,
    int limit = 20,
    String? employeeType,
  }) async {
    try {
      final token = await _getToken();

      final queryParameters = <String, String>{
        'status': 'SUBMITTED',
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (employeeType != null &&
          employeeType.isNotEmpty &&
          employeeType != 'ALL') {
        queryParameters['employee_type'] = employeeType;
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
              'Gagal mengambil aktivitas yang menunggu persetujuan.',
        );
      }

      if (decoded['data'] is! List) {
        throw Exception('Data aktivitas tidak valid.');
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
  // DETAIL AKTIVITAS DAN FOTO
  // =========================================================

  static Future<Map<String, dynamic>> getActivityDetail(
    int submissionId,
  ) async {
    try {
      final token = await _getToken();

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

  // =========================================================
  // SETUJUI AKTIVITAS
  // =========================================================

  static Future<Map<String, dynamic>> approveActivity(
    int submissionId,
  ) async {
    return _submitDecision(
      submissionId: submissionId,
      endpoint: 'approve',
    );
  }

  // =========================================================
  // TOLAK AKTIVITAS
  // =========================================================

  static Future<Map<String, dynamic>> rejectActivity({
    required int submissionId,
    required String remarks,
  }) async {
    if (remarks.trim().isEmpty) {
      throw Exception('Alasan penolakan wajib diisi.');
    }

    return _submitDecision(
      submissionId: submissionId,
      endpoint: 'reject',
      body: {
        'remarks': remarks.trim(),
      },
    );
  }

  // =========================================================
  // PROSES KEPUTUSAN
  // =========================================================

  static Future<Map<String, dynamic>> _submitDecision({
    required int submissionId,
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    try {
      final token = await _getToken();

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/activities/'
        '$submissionId/$endpoint',
      );

      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body ?? {}),
      ).timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format respons server tidak valid.');
      }

      if (response.statusCode != 200 ||
          decoded['success'] != true) {
        throw Exception(
          decoded['message'] ??
              'Gagal memproses persetujuan aktivitas.',
        );
      }

      return decoded;
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat memproses keputusan. Periksa koneksi internet.',
      );
    }
  }
}
