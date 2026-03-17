import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final authStorageProvider = Provider<AuthStorage>((_) => AuthStorage());

/// Encrypted key-value storage for Kite session credentials.
/// Uses AES-256 on Android (EncryptedSharedPreferences) and
/// Keychain on iOS (first_unlock accessibility).
class AuthStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _keyAccessToken = 'kite_access_token';
  static const _keyUserId      = 'kite_user_id';
  static const _keyUserName    = 'kite_user_name';
  static const _keyEmail       = 'kite_email';
  static const _keyLoginTime   = 'kite_login_time';

  Future<void> saveSession({
    required String accessToken,
    required String userId,
    required String userName,
    required String email,
  }) async {
    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyUserId,      value: userId);
    await _storage.write(key: _keyUserName,    value: userName);
    await _storage.write(key: _keyEmail,       value: email);
    await _storage.write(
      key:   _keyLoginTime,
      value: DateTime.now().toIso8601String(),
    );
  }

  Future<String?> getAccessToken() => _storage.read(key: _keyAccessToken);
  Future<String?> getUserId()      => _storage.read(key: _keyUserId);
  Future<String?> getUserName()    => _storage.read(key: _keyUserName);
  Future<String?> getEmail()       => _storage.read(key: _keyEmail);

  /// Kite tokens are valid until midnight IST on the login day.
  Future<bool> hasValidSession() async {
    final token = await getAccessToken();
    if (token == null) return false;

    final loginTimeStr = await _storage.read(key: _keyLoginTime);
    if (loginTimeStr == null) return false;

    const istOffset = Duration(hours: 5, minutes: 30);
    final istNow   = DateTime.now().toUtc().add(istOffset);
    final istLogin = DateTime.parse(loginTimeStr).toUtc().add(istOffset);
    final expiry   = DateTime(istLogin.year, istLogin.month, istLogin.day + 1);

    return istNow.isBefore(expiry);
  }

  Future<void> clearSession() => _storage.deleteAll();
}
