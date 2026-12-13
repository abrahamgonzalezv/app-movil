import '../domain/usuario.dart';

abstract class AuthRepositorio {
  Future<ResultadoLogin> login(String correo, String contrasena);
  Future<SesionMe> obtenerMe(String token);
  Future<String> recuperarContrasena(String correo);
  Future<void> logout(String token);
}
