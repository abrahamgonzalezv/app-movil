import '../domain/usuario.dart';

abstract class AuthRepositorio {
  Future<ResultadoLogin> login(String correo, String contrasena);
  Future<SesionMe> obtenerMe(String token);
  Future<String> recuperarContrasena(String correo);
  Future<String> cambiarContrasena({
    required String actual,
    required String nueva,
  });
  Future<void> logout(String token);
}
