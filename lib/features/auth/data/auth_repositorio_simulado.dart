import '../../../core/api/error_api.dart';
import '../../../core/config/entorno.dart';
import '../domain/curso.dart';
import '../domain/usuario.dart';
import 'auth_repositorio.dart';

class _EstadoIntentosCorreo {
  final List<DateTime> fallos = [];
  DateTime? bloqueadoHasta;
}

class AuthRepositorioSimulado implements AuthRepositorio {
  static const int _maxIntentosFallidos = 5;
  static const Duration _ventanaIntentos = Duration(minutes: 15);
  static const Duration _duracionBloqueo = Duration(minutes: 15);

  static final Map<String, _EstadoIntentosCorreo> _intentosPorCorreo = {};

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

  void _verificarSinRed() {
    if (Entorno.simularSinRed) {
      throw const ErrorSinRed();
    }
  }

  String _normalizarCorreo(String correo) => correo.trim().toLowerCase();

  @override
  Future<ResultadoLogin> login(String correo, String contrasena) async {
    _verificarSinRed();
    await Future.delayed(const Duration(milliseconds: 800));

    final correoNorm = _normalizarCorreo(correo);
    final ahora = DateTime.now();
    final estado = _intentosPorCorreo.putIfAbsent(
      correoNorm,
      () => _EstadoIntentosCorreo(),
    );

    // 1. Si está bloqueado, responder 429 con segundos restantes
    if (estado.bloqueadoHasta != null) {
      if (ahora.isBefore(estado.bloqueadoHasta!)) {
        final segundosRestantes =
            estado.bloqueadoHasta!.difference(ahora).inSeconds;
        throw ErrorApi.respuesta429CuentaBloqueada(
          reintentarEnSegundos: segundosRestantes > 0 ? segundosRestantes : 1,
        );
      } else {
        estado.bloqueadoHasta = null;
        estado.fallos.clear();
      }
    }

    // 2. Validar credenciales
    final usuario = _usuariosPorCorreo[correoNorm];
    if (contrasena != 'Prueba123' || usuario == null) {
      estado.fallos.removeWhere((t) => ahora.difference(t) > _ventanaIntentos);
      estado.fallos.add(ahora);

      if (estado.fallos.length >= _maxIntentosFallidos) {
        estado.bloqueadoHasta = ahora.add(_duracionBloqueo);
        estado.fallos.clear();
        throw ErrorApi.respuesta429CuentaBloqueada(
          reintentarEnSegundos: _duracionBloqueo.inSeconds,
        );
      }

      throw ErrorApi(
        codigo: 'credenciales_invalidas',
        mensaje: 'Correo o contraseña incorrectos.',
      );
    }

    // 3. Login correcto: limpiar fallos previos
    estado.fallos.clear();
    estado.bloqueadoHasta = null;

    return ResultadoLogin(token: _tokensPorCorreo[correoNorm]!, usuario: usuario);
  }

  @override
  Future<SesionMe> obtenerMe(String token) async {
    _verificarSinRed();
    await Future.delayed(const Duration(milliseconds: 800));

    final tokenLimpio = token.trim();
    if (tokenLimpio.isEmpty) {
      throw ErrorApi(
        codigo: 'sesion_invalida',
        mensaje: 'La sesión no es válida o ha expirado.',
      );
    }

    switch (tokenLimpio) {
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
            Curso(id: 201, nombre: 'taller', estado: 'activa'),
            Curso(id: 202, nombre: 'programacion', estado: 'activa'),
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
        return SesionMe(
          usuario: _usuariosPorCorreo['alumno@prueba.app']!,
          perfiles: ['alumno'],
          cursos: [Curso(id: 101, nombre: 'Curso 1', estado: 'activa')],
        );

      default:
        throw ErrorApi(
          codigo: 'sesion_invalida',
          mensaje: 'La sesión no es válida o ha expirado.',
        );
    }
  }

  @override
  Future<String> recuperarContrasena(String correo) async {
    _verificarSinRed();
    await Future.delayed(const Duration(milliseconds: 800));
    return 'Si el correo está registrado, te enviamos un enlace para cambiar tu contraseña.';
  }

  @override
  Future<void> logout(String token) async {
    _verificarSinRed();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  @override
  Future<String> cambiarContrasena({
    required String actual,
    required String nueva,
  }) async {
    _verificarSinRed();
    await Future.delayed(const Duration(milliseconds: 800));

    if (actual != 'Prueba123') {
      throw ErrorApi(
        codigo: 'datos_invalidos',
        mensaje: 'La contraseña actual no es correcta.',
      );
    }

    if (nueva.length < 8) {
      throw ErrorApi(
        codigo: 'datos_invalidos',
        mensaje: 'La nueva contraseña debe tener al menos 8 caracteres.',
      );
    }

    // Simula 200 { "mensaje": "Tu contraseña se actualizó." } sin persistir el cambio.
    return 'Tu contraseña se actualizó.';
  }
}
