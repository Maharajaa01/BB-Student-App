import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// The session token and the install id. Keychain on iOS, encrypted
/// storage on Android. Nothing else in the app stores the token.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            );

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'parent_token';
  static const _deviceIdKey = 'device_id';

  /// Held in memory after the first read so every request does not hit the keystore.
  String? _token;
  bool _loaded = false;

  String? get token => _token;

  Future<String?> loadToken() async {
    if (_loaded) return _token;
    try {
      _token = await _storage.read(key: _tokenKey);
    } catch (_) {
      // A keystore that cannot be read (e.g. restored backup on a new phone):
      // treat as signed out.
      _token = null;
      await _safeDelete(_tokenKey);
    }
    _loaded = true;
    return _token;
  }

  Future<void> saveToken(String token) async {
    _token = token;
    _loaded = true;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _token = null;
    _loaded = true;
    await _safeDelete(_tokenKey);
  }

  /// A stable id for this install, so signing in again replaces the old session.
  Future<String> deviceId() async {
    try {
      final existing = await _storage.read(key: _deviceIdKey);
      if (existing != null && existing.isNotEmpty) return existing;
    } catch (_) {
      // Fall through and mint a new one.
    }
    final id = const Uuid().v4();
    try {
      await _storage.write(key: _deviceIdKey, value: id);
    } catch (_) {}
    return id;
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }
}
