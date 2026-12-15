import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Client REST ringan untuk berkomunikasi dengan backend Render (Neon PostgreSQL).
class ApiClient {
  final String? _baseUrl;
  final String? _appKey;
  final http.Client Function() _clientFactory;
  final Duration timeout;

  ApiClient({
    String? baseUrl,
    String? appKey,
    http.Client Function()? clientFactory,
    this.timeout = const Duration(seconds: 25),
  })  : _baseUrl = baseUrl,
        _appKey = appKey,
        _clientFactory = clientFactory ?? http.Client.new;

  Uri _uri(String path) => Uri.parse('${_baseUrl ?? AppConfig.apiBaseUrl}$path');

  Map<String, String> _headers({String? token, bool withJson = false}) {
    final headers = <String, String>{
      'accept': 'application/json',
      if (withJson) 'content-type': 'application/json',
    };
    final kunci = _appKey ?? AppConfig.appKey;
    if (kunci.isNotEmpty) headers['x-app-key'] = kunci;
    if (token != null && token.isNotEmpty) headers['authorization'] = 'Bearer $token';
    return headers;
  }

  Future<Map<String, dynamic>> getJson(String path, {String? token}) =>
      _kirim('GET', path, token: token);

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) =>
      _kirim('POST', path, body: body, token: token);

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) =>
      _kirim('PUT', path, body: body, token: token);

  Future<Map<String, dynamic>> deleteJson(String path, {String? token}) =>
      _kirim('DELETE', path, token: token);

  Future<Map<String, dynamic>> _kirim(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final client = _clientFactory();
    try {
      final uri = _uri(path);
      final headers = _headers(token: token, withJson: body != null);
      final encoded = body == null ? null : jsonEncode(body);

      final http.Response res;
      switch (method) {
        case 'GET':
          res = await client.get(uri, headers: headers).timeout(timeout);
        case 'POST':
          res = await client.post(uri, headers: headers, body: encoded).timeout(timeout);
        case 'PUT':
          res = await client.put(uri, headers: headers, body: encoded).timeout(timeout);
        case 'DELETE':
          res = await client.delete(uri, headers: headers).timeout(timeout);
        default:
          throw ApiException('Metode HTTP tidak didukung: $method');
      }

      Map<String, dynamic> data = const {};
      if (res.body.isNotEmpty) {
        try {
          final parsed = jsonDecode(res.body);
          if (parsed is Map<String, dynamic>) data = parsed;
        } catch (_) {}
      }

      if (res.statusCode < 200 || res.statusCode >= 300) {
        final msg = data['error'] is String && (data['error'] as String).trim().isNotEmpty
            ? (data['error'] as String).trim()
            : _pesanStatusDefault(res.statusCode);
        throw ApiException(msg, statusCode: res.statusCode);
      }

      return data;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Server kelamaan merespons. Cek internetmu lalu coba lagi ya.');
    } on http.ClientException {
      throw const ApiException('Tidak bisa terhubung ke server. Cek koneksi internetmu ya.');
    } catch (_) {
      throw const ApiException('Gagal menghubungi server. Coba lagi sebentar ya.');
    } finally {
      client.close();
    }
  }

  static String _pesanStatusDefault(int status) {
    if (status == 401) return 'Sesi tidak valid. Silakan masuk kembali.';
    if (status == 429) return 'Terlalu banyak percobaan. Coba lagi sebentar ya.';
    if (status == 503) return 'Server sedang sibuk atau database belum siap. Coba lagi sebentar.';
    return 'Terjadi kesalahan server (kode $status). Coba lagi nanti.';
  }
}
