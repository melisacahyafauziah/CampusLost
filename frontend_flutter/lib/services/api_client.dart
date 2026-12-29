import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../api_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class UploadFilePayload {
  const UploadFilePayload({
    required this.bytes,
    required this.filename,
  });

  final Uint8List bytes;
  final String filename;

  MediaType get mediaType {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _headers({String? token, bool jsonBody = false}) {
    final map = <String, String>{
      'Accept': 'application/json',
    };
    if (jsonBody) {
      map['Content-Type'] = 'application/json';
    }
    if (token != null && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> body = {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } catch (_) {
        body = {};
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final errorMessage = body['error'] as String? ??
        'Permintaan gagal diproses (HTTP ${response.statusCode}).';
    throw ApiException(errorMessage, statusCode: response.statusCode);
  }

  Future<Map<String, dynamic>> get(String path, {String? token}) async {
    try {
      final response = await _client
          .get(ApiConfig.uri(path), headers: _headers(token: token))
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server habis waktu. Periksa jaringan Anda.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server CampusLost. Periksa URL backend dan koneksi internet.',
      );
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await _client
          .post(
            ApiConfig.uri(path),
            headers: _headers(token: token, jsonBody: true),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server habis waktu. Coba beberapa saat lagi.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Gagal mengirim data ke server CampusLost.');
    }
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await _client
          .patch(
            ApiConfig.uri(path),
            headers: _headers(token: token, jsonBody: true),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server habis waktu.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Gagal memperbarui data di server.');
    }
  }

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await _client
          .put(
            ApiConfig.uri(path),
            headers: _headers(token: token, jsonBody: true),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server habis waktu.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Gagal memperbarui data di server.');
    }
  }

  Future<Map<String, dynamic>> delete(String path, {String? token}) async {
    try {
      final response = await _client
          .delete(ApiConfig.uri(path), headers: _headers(token: token))
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server habis waktu.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Gagal menghapus data di server.');
    }
  }

  Future<Map<String, dynamic>> sendMultipart({
    required String method,
    required String path,
    required Map<String, String> fields,
    UploadFilePayload? image,
    String? token,
  }) async {
    try {
      final request = http.MultipartRequest(method, ApiConfig.uri(path));
      request.headers.addAll(_headers(token: token));
      request.fields.addAll(fields);

      if (image != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            image.bytes,
            filename: image.filename,
            contentType: image.mediaType,
          ),
        );
      }

      final streamed = await request.send().timeout(ApiConfig.uploadTimeout);
      final response = await http.Response.fromStream(streamed);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Unggahan foto melebihi batas waktu. Coba ukuran foto lebih kecil.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Gagal mengunggah data dan foto ke server.');
    }
  }
}
