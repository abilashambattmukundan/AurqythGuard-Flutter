import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionStore {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  Future<String?> readAccessToken() => _storage.read(key: 'access_token');
  Future<void> saveSession({required String token, required Map<String, dynamic> profile}) async {
    await _storage.write(key: 'access_token', value: token);
    await _storage.write(key: 'profile', value: profile.toString());
  }
  Future<bool> biometricEnabled() async => (await _storage.read(key: 'biometric_enabled')) == 'true';
  Future<void> setBiometricEnabled(bool enabled) => _storage.write(key: 'biometric_enabled', value: enabled ? 'true' : 'false');
  Future<void> clear() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'profile');
    await _storage.delete(key: 'biometric_enabled');
  }
}
