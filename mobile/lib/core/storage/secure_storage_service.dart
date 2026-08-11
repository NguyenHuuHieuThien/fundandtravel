import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService() : _storage = const FlutterSecureStorage();

  static const String _kAccessToken = 'access_token';
  static const String _kRefreshToken = 'refresh_token';
  static const String _kUserId = 'user_id';
  static const String _kSelectedGroupId = 'selected_group_id';

  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _kAccessToken, value: token);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _kAccessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _kRefreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _kRefreshToken);
  }

  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _kUserId, value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: _kUserId);
  }

  Future<void> saveSelectedGroupId(String groupId) async {
    await _storage.write(key: _kSelectedGroupId, value: groupId);
  }

  Future<String?> getSelectedGroupId() async {
    return await _storage.read(key: _kSelectedGroupId);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
