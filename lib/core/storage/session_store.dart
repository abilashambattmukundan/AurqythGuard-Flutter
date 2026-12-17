import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStore {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  Future<String?> readAccessToken() => _storage.read(key: 'access_token');
  Future<String?> readRefreshToken() => _storage.read(key: 'refresh_token');

  Future<void> saveSession({
    required String token,
    required String refreshToken,
    required Map<String, dynamic> profile,
  }) async {
    await saveTokens(token: token, refreshToken: refreshToken);
    final safeProfile = Map<String, dynamic>.from(profile)
      ..remove('accessToken')
      ..remove('refreshToken')
      ..remove('token');
    await _storage.write(key: 'profile', value: jsonEncode(safeProfile));
  }

  Future<void> saveTokens({required String token, required String refreshToken}) async {
    if (token.isEmpty || refreshToken.isEmpty) {
      throw ArgumentError('Both access and refresh tokens are required.');
    }
    // Persist the rotated refresh token first so a process interruption cannot
    // leave the client holding only the now-revoked previous refresh token.
    await _storage.write(key: 'refresh_token', value: refreshToken);
    await _storage.write(key: 'access_token', value: token);
  }

  Future<Map<String, dynamic>?> readProfile() async {
    final value = await _storage.read(key: 'profile');
    if (value == null || value.isEmpty) return null;
    final decoded = jsonDecode(value);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  Future<bool> biometricEnabled() async =>
      (await _storage.read(key: 'biometric_enabled')) == 'true';

  Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: 'biometric_enabled', value: enabled ? 'true' : 'false');

  Future<void> clear() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'profile');
    await _storage.delete(key: 'biometric_enabled');
  }
}
