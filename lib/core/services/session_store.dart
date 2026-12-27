import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the login in the phone's secure storage (Keychain or Keystore).
class SessionStore {
  static const _storage = FlutterSecureStorage();
  static const _key = 'session_token';

  String? _token;

  /// `null` when nobody is logged in.
  String? get token => _token;

  /// Reads the saved login. Call it once when the app opens.
  Future<void> load() async => _token = await _storage.read(key: _key);

  Future<void> save(String token) async {
    _token = token;
    await _storage.write(key: _key, value: token);
  }

  Future<void> clear() async {
    _token = null;
    await _storage.delete(key: _key);
  }
}

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());
