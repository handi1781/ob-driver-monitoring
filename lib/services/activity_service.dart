
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_config.dart';

class ActivityService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<Map<String, dynamic>> createActivity({
    required int jobdeskId,
    required String startAt,
    required String endAt,
    required String description,
    required List<String> photoPaths,
  }) async {
    try {
      if (photoPaths.isEmpty || photoPaths.length > 5) {
        throw Exception('Pilih minimal 1 dan maksimal 5 foto.');
      }

      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/api/activities',
      );

      final request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['jobdesk_id'] = jobdeskId.toString();
      request.fields['start_at'] = startAt;
      request.fields['end_at'] = endAt;
      request.fields['description'] = description;

      for (final photoPath in photoPaths) {
        final extension =
            photoPath.split('.').last.toLowerCase();

        MediaType contentType;

        if (extension == 'jpg' || extension == 'jpeg') {
          contentType = MediaType('image', 'jpeg');
        } else if (extension == 'png') {
          contentType = MediaType('image', 'png');
        } else {
          throw Exception(
            'Format foto harus JPG, JPEG, atau PNG.',
          );
        }

        final photoFile = File(photoPath);

        if (!await photoFile.exists()) {
          throw Exception('File foto tidak ditemukan: $photoPath');
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'photos',
            photoPath,
            contentType: contentType,
          ),
        );
      }

      final streamedResponse = await request
          .send()
          .timeout(const Duration(seconds: 60));

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final Map<String, dynamic> result =
          jsonDecode(response.body);

      if (response.statusCode != 201 ||
          result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Gagal menyimpan aktivitas.',
        );
      }

      return result;
    } catch (e) {
      if (e is Exception) rethrow;

      throw Exception(
        'Tidak dapat mengirim aktivitas ke server.',
      );
    }
  }
}
