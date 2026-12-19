import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/almacen_sesion.dart';
import '../domain/curso.dart';
import '../domain/usuario.dart';

class SesionEstado {
  final SesionMe? sesion;
  final Usuario? usuario;
  final List<String> perfiles;
  final String? perfilActivo;
  final List<Curso> cursos;
  final Curso? cursoActivo;
  final bool cargando;

  const SesionEstado({
    this.sesion,
    this.usuario,
    this.perfiles = const [],
    this.perfilActivo,
    this.cursos = const [],
    this.cursoActivo,
    this.cargando = false,
  });

  List<Curso> get cursosActivos =>
      cursos.where((c) => c.estado.toLowerCase() == 'activa').toList();

  bool get tieneSesion => usuario != null;
  bool get puedeCambiarPerfil => perfiles.length == 2;
  bool get puedeCambiarCurso => cursosActivos.length > 1;

  SesionEstado copyWith({
    SesionMe? sesion,
    Usuario? usuario,
    List<String>? perfiles,
    String? perfilActivo,
    List<Curso>? cursos,
    Curso? cursoActivo,
    bool? cargando,
    bool limpiarPerfil = false,
    bool limpiarCurso = false,
  }) {
    return SesionEstado(
      sesion: sesion ?? this.sesion,
      usuario: usuario ?? this.usuario,
      perfiles: perfiles ?? this.perfiles,
      perfilActivo: limpiarPerfil ? null : (perfilActivo ?? this.perfilActivo),
      cursos: cursos ?? this.cursos,
      cursoActivo: limpiarCurso ? null : (cursoActivo ?? this.cursoActivo),
      cargando: cargando ?? this.cargando,
    );
  }
}

final almacenSesionProvider = Provider<AlmacenSesion>((ref) {
  return const AlmacenSesion();
});

final sesionProvider = NotifierProvider<SesionNotifier, SesionEstado>(
  SesionNotifier.new,
);

class SesionNotifier extends Notifier<SesionEstado> {
  @override
  SesionEstado build() => const SesionEstado();

  String? _claveUsuario(Usuario? usuario) {
    final raw = usuario?.correo.trim().toLowerCase();
    if (raw == null || raw.isEmpty) return null;
    return raw;
  }

  /// Carga la sesión desde SesionMe y aplica la última elección guardada.
  Future<void> hidratarDesdeSesionMe(SesionMe sesion) async {
    state = state.copyWith(cargando: true);
    final almacen = ref.read(almacenSesionProvider);
    final clave = _claveUsuario(sesion.usuario);

    final perfiles = sesion.perfiles;
    final cursos = sesion.cursos;
    final cursosActivos =
        cursos.where((c) => c.estado.toLowerCase() == 'activa').toList();

    String? perfilGuardado;
    String? cursoGuardadoId;

    if (clave != null) {
      final eleccion = await almacen.leerUltimaEleccion(clave);
      perfilGuardado = eleccion.perfilId;
      cursoGuardadoId = eleccion.cursoId;
    }

    String? perfilResuelto;
    if (perfilGuardado != null && perfiles.contains(perfilGuardado)) {
      perfilResuelto = perfilGuardado;
    } else if (perfiles.length == 1) {
      perfilResuelto = perfiles.first;
    }

    Curso? cursoResuelto;
    if (cursoGuardadoId != null) {
      for (final c in cursosActivos) {
        if (c.id.toString() == cursoGuardadoId) {
          cursoResuelto = c;
          break;
        }
      }
    }
    if (cursoResuelto == null &&
        perfilResuelto?.toLowerCase() == 'alumno' &&
        cursosActivos.length == 1) {
      cursoResuelto = cursosActivos.first;
    }

    state = SesionEstado(
      sesion: sesion,
      usuario: sesion.usuario,
      perfiles: perfiles,
      perfilActivo: perfilResuelto,
      cursos: cursos,
      cursoActivo: cursoResuelto,
      cargando: false,
    );
  }

  /// Guarda la selección de perfil y curso y la persiste en AlmacenSesion.
  Future<void> confirmarSeleccion({
    required String perfil,
    Curso? curso,
  }) async {
    final esAlumno = perfil.toLowerCase() == 'alumno';
    final cursoFinal = esAlumno ? curso : null;

    state = state.copyWith(
      perfilActivo: perfil,
      cursoActivo: cursoFinal,
      limpiarCurso: cursoFinal == null,
    );

    final clave = _claveUsuario(state.usuario);
    if (clave == null) return;

    await ref.read(almacenSesionProvider).guardarUltimaEleccion(
          claveUsuario: clave,
          perfilId: perfil,
          cursoId: cursoFinal?.id.toString(),
        );
  }

  /// Cambia de perfil sin cerrar sesión.
  Future<void> cambiarPerfil(String nuevoPerfil) async {
    if (!state.perfiles.contains(nuevoPerfil)) return;
    final esAlumno = nuevoPerfil.toLowerCase() == 'alumno';
    final cursosActivos = state.cursosActivos;
    final cursoNext = esAlumno
        ? (cursosActivos.contains(state.cursoActivo)
            ? state.cursoActivo
            : (cursosActivos.isNotEmpty ? cursosActivos.first : null))
        : null;

    await confirmarSeleccion(perfil: nuevoPerfil, curso: cursoNext);
  }

  /// Cambia de curso sin cerrar sesión.
  Future<void> cambiarCurso(Curso nuevoCurso) async {
    final perfil = state.perfilActivo ?? 'alumno';
    await confirmarSeleccion(perfil: perfil, curso: nuevoCurso);
  }

  void limpiar() {
    state = const SesionEstado();
  }
}
