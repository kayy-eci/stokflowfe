import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Error khusus yang dikembalikan saat request ke backend gagal
/// atau mendapat response error.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode, $message)';
}

/// Dipanggil saat backend membalas 401 (token expired / tidak valid)
/// padahal request membawa token. Dipasang sekali dari [AuthNotifier]
/// supaya sesi otomatis diakhiri (auto logout) di semua service.
typedef UnauthorizedHandler = void Function();

/// Client HTTP kecil untuk kebutuhan API StokFlow.
/// Token disimpan di sini dan dikirim sebagai Bearer token.
class ApiClient {
  ApiClient({
    this.baseUrl = 'https://stokflowbe-production.up.railway.app/api',
    this.onUnauthorized,
  });

  final String baseUrl;
  String? token;

  /// Lihat [UnauthorizedHandler]. Hanya terpicu kalau token terpasang,
  /// jadi kegagalan login (token null) tidak ikut memicu logout.
  UnauthorizedHandler? onUnauthorized;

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

  Future<Map<String, dynamic>> put(String path, {Object? body}) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> patch(String path, {Object? body}) async {
    final response = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body ?? <String, dynamic>{}),
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
    );
    return _parseResponse(response);
  }

  /// Kirim satu file sebagai multipart dengan nama field [field].
  /// Dipakai untuk upload foto produk ke Cloudinary lewat backend.
  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    String? contentType,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(
      http.MultipartFile.fromBytes(
        field,
        bytes,
        filename: filename,
        contentType: contentType == null ? null : MediaType.parse(contentType),
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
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
      if (response.statusCode == 401 && token != null) {
        onUnauthorized?.call();
      }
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
