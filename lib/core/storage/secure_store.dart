import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  final FlutterSecureStorage storage;
  const SecureStore([this.storage = const FlutterSecureStorage()]);
  Future<String?> readToken() => storage.read(key: 'bookie_token');
  Future<void> writeToken(String token) =>
      storage.write(key: 'bookie_token', value: token);
  Future<void> clear() => storage.delete(key: 'bookie_token');
}
