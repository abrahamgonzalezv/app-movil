import '../../../core/api/error_api.dart';
import '../domain/curso.dart';
import '../domain/usuario.dart';
import 'auth_repositorio.dart';

class AuthRepositorioSimulado implements AuthRepositorio {
  static final Map<String, Usuario> _usuariosPorCorreo = {
    'alumno@prueba.app': Usuario(
      id: 1,
      nombre: 'Alumno Prueba',
      correo: 'alumno@prueba.app',
    ),
    'varios@prueba.app': Usuario(
      id: 2,
      nombre: 'Varios Cursos Prueba',
      correo: 'varios@prueba.app',
    ),
    'profesor@prueba.app': Usuario(
      id: 3,
      nombre: 'Profesor Prueba',
      correo: 'profesor@prueba.app',
    ),
    'ambos@prueba.app': Usuario(
      id: 4,
      nombre: 'Ambos Perfiles Prueba',
      correo: 'ambos@prueba.app',
    ),
    'baja@prueba.app': Usuario(
      id: 5,
      nombre: 'Alumno Baja Prueba',
      correo: 'baja@prueba.app',
    ),
  };

  static final Map<String, String> _tokensPorCorreo = {
    'alumno@prueba.app': 'token_simulado_alumno',
    'varios@prueba.app': 'token_simulado_varios',
    'profesor@prueba.app': 'token_simulado_profesor',
    'ambos@prueba.app': 'token_simulado_ambos',
    'baja@prueba.app': 'token_simulado_baja',
  };

  @override
  Future<ResultadoLogin> login(String correo, String contrasena) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final usuario = _usuariosPorCorreo[correo];
    if (contrasena != 'Prueba123' || usuario == null) {
      throw ErrorApi(
        codigo: 'credenciales_invalidas',
        mensaje: 'Correo o contraseña incorrectos.',
      );
    }

    return ResultadoLogin(token: _tokensPorCorreo[correo]!, usuario: usuario);
  }

  @override
  Future<SesionMe> obtenerMe(String token) async {
    await Future.delayed(const Duration(milliseconds: 800));

    switch (token) {
      case 'token_simulado_varios':
        return SesionMe(
          usuario: _usuariosPorCorreo['varios@prueba.app']!,
          perfiles: ['alumno'],
          cursos: [
            Curso(id: 101, nombre: 'Curso 1', estado: 'activa'),
            Curso(id: 102, nombre: 'Curso 2', estado: 'activa'),
          ],
        );

      case 'token_simulado_profesor':
        return SesionMe(
          usuario: _usuariosPorCorreo['profesor@prueba.app']!,
          perfiles: ['profesor'],
          cursos: [
            Curso(id: 201, nombre: 'Curso 1', estado: 'activa'),
            Curso(id: 202, nombre: 'Curso 2', estado: 'activa'),
          ],
        );

      case 'token_simulado_ambos':
        return SesionMe(
          usuario: _usuariosPorCorreo['ambos@prueba.app']!,
          perfiles: ['alumno', 'profesor'],
          cursos: [Curso(id: 101, nombre: 'Curso 1', estado: 'activa')],
        );

      case 'token_simulado_baja':
        return SesionMe(
          usuario: _usuariosPorCorreo['baja@prueba.app']!,
          perfiles: ['alumno'],
          cursos: [],
        );

      case 'token_simulado_alumno':
      default:
        return SesionMe(
          usuario: _usuariosPorCorreo['alumno@prueba.app']!,
          perfiles: ['alumno'],
          cursos: [Curso(id: 101, nombre: 'Curso 1', estado: 'activa')],
        );
    }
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
