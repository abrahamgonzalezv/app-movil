import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AlmacenSesion {
  static const _claveToken = 'token_sesion';
  final FlutterSecureStorage _storage;

  const AlmacenSesion({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> guardarToken(String token) async {
    await _storage.write(key: _claveToken, value: token);
  }

  Future<String?> leerToken() async {
    return _storage.read(key: _claveToken);
  }

  Future<void> borrarToken() async {
    await _storage.delete(key: _claveToken);
  }
}