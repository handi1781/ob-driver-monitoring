
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';

class DeviceTokenService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<void> registerToken(String fcmToken) async {
    try {
      final authToken = await _storage.read(key: 'auth_token');

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Sesi login tidak ditemukan.');
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/device-tokens',
      );

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'fcm_token': fcmToken,
              'platform': 'ANDROID',
            }),
          )
          .timeout(const Duration(seconds: 30));

      final Map<String, dynamic> result =
          jsonDecode(response.body);

      if (response.statusCode != 200 ||
          result['success'] != true) {
        throw Exception(
          result['message'] ??
              'Gagal mendaftarkan perangkat.',
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat mendaftarkan perangkat ke server.',
      );
    }
  }

  static Future<void> deactivateToken(String fcmToken) async {
    try {
      final authToken = await _storage.read(key: 'auth_token');

      if (authToken == null || authToken.isEmpty) return;

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/device-tokens/deactivate',
      );

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode({
              'fcm_token': fcmToken,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Gagal menonaktifkan token perangkat.');
      }
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat menonaktifkan token perangkat.',
      );
    }
  }
}
