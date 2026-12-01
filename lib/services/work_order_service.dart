
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import './api_config.dart';
import 'auth_service.dart';

class WorkOrderService {
  // =========================================================
  // TOKEN
  // =========================================================

  static Future<String> _getToken() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return token;
  }

  // =========================================================
  // PARSE RESPONSE
  // =========================================================

  static Map<String, dynamic> _parseResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Format respons server tidak valid.');
    } catch (_) {
      throw Exception(
        'Respons server tidak valid. HTTP ${response.statusCode}.',
      );
    }
  }

  // =========================================================
  // DETAIL PENUGASAN
  // =========================================================

  static Future<Map<String, dynamic>> getWorkOrderDetail(
    int workOrderId,
  ) async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/$workOrderId',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil detail penugasan.',
    );
  }

  // =========================================================
  // DAFTAR PENUGASAN MILIK USER
  // =========================================================

  static Future<List<Map<String, dynamic>>> getMyWorkOrders() async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/my',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      final List data = result['data'] ?? [];

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil daftar penugasan.',
    );
  }

  // =========================================================
  // DAFTAR PENUGASAN MENUNGGU APPROVAL SPV
  // =========================================================

  static Future<List<Map<String, dynamic>>>
      getPendingWorkOrders() async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/pending',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      final List data = result['data'] ?? [];

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception(
      result['message'] ??
          'Gagal mengambil daftar approval penugasan.',
    );
  }

  // =========================================================
  // APPROVE PENUGASAN
  // =========================================================

  static Future<Map<String, dynamic>> approveWorkOrder({
    required int workOrderId,
    String remarks = '',
  }) async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/$workOrderId/approve',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'remarks': remarks,
      }),
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal menyetujui penugasan.',
    );
  }

  // =========================================================
  // REJECT PENUGASAN
  // =========================================================

  static Future<Map<String, dynamic>> rejectWorkOrder({
    required int workOrderId,
    required String remarks,
  }) async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/$workOrderId/reject',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'remarks': remarks,
      }),
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal menolak penugasan.',
    );
  }

  // =========================================================
  // MEMBUAT PENUGASAN
  // start_at otomatis dicatat oleh backend.
  // end_at otomatis dicatat setelah semua OB/Driver selesai.
  // =========================================================

  static Future<Map<String, dynamic>> createWorkOrder({
    required String title,
    required String description,
    required String location,
    required String priority,
    required List<int> employeeIds,
  }) async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'location': location,
        'priority': priority,
        'employeeIds': employeeIds,
      }),
    );

    final result = _parseResponse(response);

    if (response.statusCode == 201 &&
        result['success'] == true) {
      return result;
    }

    throw Exception(
      result['message'] ?? 'Gagal membuat penugasan.',
    );
  }

  // =========================================================
  // DAFTAR PENUGASAN UNTUK OB / DRIVER
  // =========================================================

  static Future<List<Map<String, dynamic>>>
      getAssignedWorkOrders() async {
    final token = await _getToken();

    final url = Uri.parse(
      '${ApiConfig.baseUrl}/api/work-orders/assigned',
    );

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final result = _parseResponse(response);

    if (response.statusCode == 200 &&
        result['success'] == true) {
      final List data = result['data'] ?? [];

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception(
      result['message'] ??
          'Gagal mengambil daftar penugasan OB/Driver.',
    );
  }

  // =========================================================
  // MENYELESAIKAN PENUGASAN OB / DRIVER
  // =========================================================


static Future<Map<String, dynamic>> completeWorkOrder({
  required int workOrderId,
  required File photo,
  String completionNote = '',
}) async {
  final token = await _getToken();

  final url = Uri.parse(
    '${ApiConfig.baseUrl}/api/work-orders/$workOrderId/complete',
  );

  final request = http.MultipartRequest('POST', url);

  request.headers.addAll({
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  });

  request.fields['completionNote'] = completionNote;

  request.files.add(
    await http.MultipartFile.fromPath(
      'photo',
      photo.path,
    ),
  );

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  final Map<String, dynamic> result;

  try {
    result = jsonDecode(response.body);
  } catch (_) {
    throw Exception(
      'Respons server tidak valid. HTTP ${response.statusCode}.',
    );
  }

  if (response.statusCode == 200 &&
      result['success'] == true) {
    return result;
  }

  throw Exception(
    result['message'] ?? 'Gagal menyelesaikan penugasan.',
  );
}

}
