import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/features/auth/domain/entities/user.dart';

@lazySingleton
class SecureStorageService {
  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';

  SecureStorageService(this._storage);

  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  Future<void> saveUser(User user) async {
    final userMap = {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'role': user.role,
      'tenant_ids': user.tenantIds,
    };
    await _storage.write(key: _userKey, value: jsonEncode(userMap));
  }

  Future<User?> getUser() async {
    final userStr = await _storage.read(key: _userKey);
    if (userStr == null) return null;
    final userMap = jsonDecode(userStr);
    return User(
      id: userMap['id'],
      email: userMap['email'],
      name: userMap['name'],
      role: userMap['role'],
      tenantIds: List<String>.from(userMap['tenant_ids'] ?? []),
    );
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
