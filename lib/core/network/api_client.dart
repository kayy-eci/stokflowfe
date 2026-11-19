import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error khusus yang dikembalikan saat request ke backend gagal
/// atau mendapat response error.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode, $message)';
}

/// Response wrapper sederhana dari backend.
/// Backend selalu mengirim `{ message, data }`.
class ApiResponse {
  final int statusCode;
  final Map<String, dynamic> body;

  ApiResponse({required this.statusCode, required this.body});

  String? get message => body['message']?.toString();

  Map<String, dynamic>? get data =>
      body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : null;
}

/// Client HTTP kecil untuk kebutuhan API StokFlow.
/// Token disimpan di sini dan dikirim sebagai Bearer token.
class ApiClient {
  ApiClient({this.baseUrl = 'http://localhost:8000/api'});

  final String baseUrl;
  String? token;

  void setToken(String? value) {
    token = value;
  }

  Future<Map<String, dynamic>> get(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> post(String path, {Object? body}) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _parseResponse(response);
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // Body bukan JSON valid, abaikan.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        data?['message']?.toString() ?? 'Terjadi kesalahan pada server',
      );
    }

    return data ?? <String, dynamic>{};
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
}
