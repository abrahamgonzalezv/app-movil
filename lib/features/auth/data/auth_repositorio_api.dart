import '../../../core/api/api_client.dart';
import '../domain/usuario.dart';
import 'auth_repositorio.dart';

class AuthRepositorioApi implements AuthRepositorio {
  final ClienteApi clienteApi;

  AuthRepositorioApi(this.clienteApi);

  @override
  Future<ResultadoLogin> login(String correo, String contrasena) async {
    // TODO: Implementar llamada real POST /auth/login con Dio
    throw UnimplementedError('API real pendiente');
  }

  @override
  Future<SesionMe> obtenerMe(String token) async {
    // TODO: Implementar llamada real GET /me con Dio
    throw UnimplementedError('API real pendiente');
  }

  @override
  Future<String> recuperarContrasena(String correo) async {
    // TODO: Implementar llamada real POST /auth/recuperar
    throw UnimplementedError('API real pendiente');
  }

    @override
  Future<String> cambiarContrasena({
    required String actual,
    required String nueva,
  }) async {
    // TODO: Implementar llamada real POST /auth/cambiar-contrasena con Dio
    throw UnimplementedError('API real pendiente');
  }


  @override
  Future<void> logout(String token) async {
    // TODO: Implementar llamada real POST /auth/logout
    throw UnimplementedError('API real pendiente');
  }
}
