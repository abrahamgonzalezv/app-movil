import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/config/entorno.dart';
import '../../../core/storage/almacen_sesion.dart';
import '../../auth/data/auth_repositorio.dart';
import '../../auth/data/auth_repositorio_simulado.dart';
import '../../auth/domain/usuario.dart';
import '../data/config_repositorio.dart';
import '../data/config_repositorio_simulado.dart';
import '../domain/config.dart';

class ArranqueScreen extends StatefulWidget {
  const ArranqueScreen({super.key});

  @override
  State<ArranqueScreen> createState() => _ArranqueScreenState();
}

class _ArranqueScreenState extends State<ArranqueScreen> {
  late final ConfigRepositorio _configRepositorio = Entorno.usarApiSimulada
      ? ConfigRepositorioSimulado()
      : ConfigRepositorioSimulado(); // TODO: reemplazar por ConfigRepositorioApi cuando esté listo

  // TODO: cambiar a AuthRepositorioApi cuando esté listo
  final AuthRepositorio _authRepositorio = AuthRepositorioSimulado();
  final AlmacenSesion _almacenSesion = const AlmacenSesion();

  @override
  void initState() {
    super.initState();
    _iniciarFlujoArranque();
  }

  Future<void> _irABienvenidaLimpiandoToken() async {
    await _almacenSesion.borrarToken();
    if (!mounted) return;
    context.go('/bienvenida');
  }

  void _navegarSegunSesion(SesionMe sesion) {
    final perfiles = sesion.perfiles;
    final cursosActivos = sesion.cursos
        .where((c) => c.estado.toLowerCase() == 'activa')
        .toList();

    final tienePerfilAlumno =
        perfiles.any((p) => p.toLowerCase() == 'alumno');
    final tienePerfilProfesor =
        perfiles.any((p) => p.toLowerCase() == 'profesor');

    if (tienePerfilAlumno && !tienePerfilProfesor && cursosActivos.isEmpty) {
      context.go('/inscripcion-no-activa');
      return;
    }

    if (perfiles.length > 1 || (tienePerfilAlumno && cursosActivos.length > 1)) {
      context.go(
        '/elegir-perfil-y-curso',
        extra: {'sesion': sesion},
      );
      return;
    }

    final perfilUnico = perfiles.isNotEmpty ? perfiles.first : 'alumno';
    final cursoUnico =
        perfilUnico.toLowerCase() == 'alumno' && cursosActivos.isNotEmpty
            ? cursosActivos.first
            : null;

    context.go(
      '/inicio-con-menu-inferior',
      extra: {
        'usuario': sesion.usuario,
        'perfil': perfilUnico,
        'curso': cursoUnico,
      },
    );
  }

  Future<void> _iniciarFlujoArranque() async {
    try {
      final Config config = await _configRepositorio.obtenerConfiguracion();
      if (!mounted) return;

      if (config.mantenimientoActivo) {
        context.go(
          '/mantenimiento-o-actualizar-app',
          extra: {
            'tipo': 'mantenimiento',
            'mensaje': config.mensajeMantenimiento.isNotEmpty
                ? config.mensajeMantenimiento
                : Entorno.mensajeMantenimientoSimulado,
          },
        );
        return;
      }

      final bool versionMenor = _esVersionMenor(
        Entorno.versionActualApp,
        config.versionMinimaAndroid,
      );
      if (versionMenor) {
        context.go(
          '/mantenimiento-o-actualizar-app',
          extra: {
            'tipo': 'actualizar',
            'mensaje': Entorno.mensajeActualizarSimulado,
          },
        );
        return;
      }

      final token = await _almacenSesion.leerToken();
      if (!mounted) return;

      if (token == null || token.isEmpty) {
        context.go('/bienvenida');
        return;
      }

      try {
        final sesion = await _authRepositorio.obtenerMe(token);
        if (!mounted) return;
        _navegarSegunSesion(sesion);
      } on ErrorApi catch (e) {
        if (e.codigo == 'sesion_invalida') {
          await _irABienvenidaLimpiandoToken();
          return;
        }
        await _irABienvenidaLimpiandoToken();
      } catch (_) {
        await _irABienvenidaLimpiandoToken();
      }
    } catch (_) {
      if (!mounted) return;
      context.go('/bienvenida');
    }
  }

  bool _esVersionMenor(String actual, String minima) {
    final partesActual =
        actual.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final partesMinima =
        minima.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (var i = 0; i < 3; i++) {
      final a = i < partesActual.length ? partesActual[i] : 0;
      final m = i < partesMinima.length ? partesMinima[i] : 0;
      if (a < m) return true;
      if (a > m) return false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school_rounded,
              size: 80,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Cargando...',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}