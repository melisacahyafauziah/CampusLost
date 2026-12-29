import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_user.dart';
import 'api_client.dart';

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  static const _tokenKey = 'campuslost_admin_token';
  static const _adminKey = 'campuslost_admin_profile';

  final ApiClient _client;

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final json = await _client.postJson('/auth/login', {
      'username': username.trim(),
      'password': password,
    });

    final token = json['token'] as String?;
    final adminJson = json['admin'] as Map<String, dynamic>?;
    if (token == null || token.isEmpty || adminJson == null) {
      throw const ApiException('Respons login dari server tidak lengkap.');
    }

    final admin = AdminUser.fromJson(adminJson);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_adminKey, jsonEncode(admin.toJson()));

    return AuthSession(token: token, admin: admin);
  }

  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;

    try {
      final json = await _client.get('/auth/me', token: token);
      final adminJson = json['admin'] as Map<String, dynamic>?;
      if (adminJson == null) return null;
      final admin = AdminUser.fromJson(adminJson);
      await prefs.setString(_adminKey, jsonEncode(admin.toJson()));
      return AuthSession(token: token, admin: admin);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await logout();
        return null;
      }
      // Jika jaringan sedang offline sementara, kembalikan cache profil bila tersedia.
      final rawAdmin = prefs.getString(_adminKey);
      if (rawAdmin != null) {
        try {
          final map = jsonDecode(rawAdmin) as Map<String, dynamic>;
          return AuthSession(token: token, admin: AdminUser.fromJson(map));
        } catch (_) {
          return null;
        }
      }
      return null;
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_adminKey);
  }
}
