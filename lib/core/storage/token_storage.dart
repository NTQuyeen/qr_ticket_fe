import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'auth_user_id';
  static const _nameKey = 'auth_name';
  static const _emailKey = 'auth_email';
  static const _roleKey = 'auth_role';

  Future<void> saveSession({
    required String token,
    required int userId,
    required String name,
    required String email,
    required String role,
  }) async {
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _userIdKey, value: userId.toString()),
      _storage.write(key: _nameKey, value: name),
      _storage.write(key: _emailKey, value: email),
      _storage.write(key: _roleKey, value: role),
    ]);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<int?> getUserId() async {
    final value = await _storage.read(key: _userIdKey);
    return value == null ? null : int.tryParse(value);
  }

  Future<String?> getName() => _storage.read(key: _nameKey);
  Future<String?> getEmail() => _storage.read(key: _emailKey);
  Future<String?> getRole() => _storage.read(key: _roleKey);
  Future<void> updateName(String name) =>
      _storage.write(key: _nameKey, value: name);

  Future<void> clearSession() async {
    await _storage.deleteAll();
  }
}
