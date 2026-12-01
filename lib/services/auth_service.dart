
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_config.dart';
import 'device_token_service.dart';
import 'notification_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const List<String> _supportedRoles = [
  'SUPERADMIN',
  'SPV_HRD',
  'SPV_GA',
  'HRD',
  'GA',
  'OB',
  'DRIVER',
  'USER',
];

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.loginUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final Map<String, dynamic> data =
          jsonDecode(response.body);

      if (response.statusCode != 200 ||
          data['success'] != true) {
        throw Exception(data['message'] ?? 'Login gagal.');
      }

      final String token = data['token']?.toString() ?? '';

      if (token.isEmpty) {
        throw Exception('Token login tidak ditemukan.');
      }

      final user = data['user'];

      if (user is! Map<String, dynamic>) {
        throw Exception('Data pengguna tidak valid.');
      }

      final List<dynamic> roles =
          user['roles'] is List ? user['roles'] : [];

      final bool isAllowed = roles.any(
        (role) => _supportedRoles.contains(role.toString()),
      );

      if (!isAllowed) {
        throw Exception(
          'Role akun belum didukung untuk aplikasi mobile.',
        );
      }

      await _storage.write(
        key: 'auth_token',
        value: token,
      );

      await _storage.write(
        key: 'user_data',
        value: jsonEncode(user),
      );

      // Daftarkan FCM Token setelah login berhasil.
      try {
        final fcmToken =
            await NotificationService.getDeviceToken();

        if (fcmToken != null && fcmToken.isNotEmpty) {
          await DeviceTokenService.registerToken(fcmToken);
        }
      } catch (e) {
        print('Pendaftaran FCM Token gagal: $e');
      }

      return {
        'success': true,
        'token': token,
        'user': user,
        'roles': roles,
      };
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Tidak dapat terhubung ke server.');
    }
  }

  static Future<void> logout() async {
    try {
      final fcmToken =
          await NotificationService.getDeviceToken();

      if (fcmToken != null && fcmToken.isNotEmpty) {
        await DeviceTokenService.deactivateToken(fcmToken);
      }
    } catch (e) {
      print('Gagal menonaktifkan FCM Token: $e');
    }

    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'user_data');
  }

  // Memeriksa sesi login saat aplikasi dibuka.
  static Future<Map<String, dynamic>?> checkSession() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      final userData = await _storage.read(key: 'user_data');

      if (token == null ||
          token.isEmpty ||
          userData == null ||
          userData.isEmpty) {
        return null;
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/auth/me'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 401 ||
          response.statusCode == 403) {
        await _storage.delete(key: 'auth_token');
        await _storage.delete(key: 'user_data');
        return null;
      }

      if (response.statusCode != 200) {
        print('SESSION: Server bermasalah: ${response.statusCode}');
        return null;
      }

      final Map<String, dynamic> result =
          jsonDecode(response.body);

      if (result['success'] != true) {
        return null;
      }

      final user = result['user'];

      if (user is! Map<String, dynamic>) {
        return null;
      }

      final List<dynamic> roles =
          user['roles'] is List ? user['roles'] : [];

      final bool isAllowed = roles.any(
        (role) => _supportedRoles.contains(role.toString()),
      );

      if (!isAllowed) {
        await _storage.delete(key: 'auth_token');
        await _storage.delete(key: 'user_data');
        return null;
      }

      await _storage.write(
        key: 'user_data',
        value: jsonEncode(user),
      );

      return {
        'success': true,
        'token': token,
        'user': user,
        'roles': roles,
      };
    } catch (e) {
      print('SESSION CHECK ERROR: $e');
      return null;
    }
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }
}
