import '../../../core/api/error_api.dart';
import '../domain/curso.dart';
import '../domain/usuario.dart';
import 'auth_repositorio.dart';

class AuthRepositorioSimulado implements AuthRepositorio {
  @override
  Future<String> login(String correo, String contrasena) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (contrasena != 'Prueba123') {
      throw ErrorApi(
        codigo: 'credenciales_invalidas',
        mensaje: 'Correo o contraseña incorrectos.',
      );
    }

    final usuariosValidos = [
      'alumno@prueba.app',
      'varios@prueba.app',
      'profesor@prueba.app',
      'ambos@prueba.app',
      'baja@prueba.app',
    ];

    if (!usuariosValidos.contains(correo)) {
      throw ErrorApi(
        codigo: 'credenciales_invalidas',
        mensaje: 'Correo o contraseña incorrectos.',
      );
    }

    return 'token_simulado_bearer_123456';
  }

  @override
  Future<SesionMe> obtenerMe(String token) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Datos simulados según los usuarios de prueba requeridos
    return SesionMe(
      usuario: Usuario(id: 15, nombre: 'Usuario Prueba', correo: 'alumno@prueba.app'),
      perfiles: ['alumno'],
      cursos: [Curso(id: 11, nombre: 'Semestre 3', estado: 'activa')],
    );
  }

  @override
  Future<String> recuperarContrasena(String correo) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return 'Si el correo está registrado, te enviamos un enlace para cambiar tu contraseña.';
  }

  @override
  Future<void> logout(String token) async {
    await Future.delayed(const Duration(milliseconds: 800));
  }
}