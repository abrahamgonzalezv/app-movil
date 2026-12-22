import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/config/entorno.dart';
import '../../../core/providers/repositorios_provider.dart';
import '../../../core/storage/almacen_sesion.dart';
import '../../auth/application/sesion_provider.dart';
import '../../auth/domain/usuario.dart';
import '../domain/config.dart';

class ArranqueScreen extends ConsumerStatefulWidget {
  const ArranqueScreen({super.key});

  @override
  ConsumerState<ArranqueScreen> createState() => _ArranqueScreenState();
}

class _ArranqueScreenState extends ConsumerState<ArranqueScreen> {
  final AlmacenSesion _almacenSesion = const AlmacenSesion();

  bool _cargando = true;
  String? _mensajeSinRed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _iniciarFlujoArranque();
      }
    });
  }

  Future<void> _irABienvenidaLimpiandoToken() async {
    await _almacenSesion.borrarToken();
    ref.read(sesionProvider.notifier).limpiar();
    if (!mounted) return;
    context.go('/bienvenida');
  }

  Future<void> _navegarSegunSesion(SesionMe sesion) async {
    final notifier = ref.read(sesionProvider.notifier);
    await notifier.hidratarDesdeSesionMe(sesion);
    if (!mounted) return;

    final estado = ref.read(sesionProvider);
    final perfiles = estado.perfiles;
    final cursosActivos = estado.cursosActivos;

    final tienePerfilAlumno = perfiles.any((p) => p.toLowerCase() == 'alumno');
    final tienePerfilProfesor = perfiles.any(
      (p) => p.toLowerCase() == 'profesor',
    );

    if (tienePerfilAlumno && !tienePerfilProfesor && cursosActivos.isEmpty) {
      context.go('/inscripcion-no-activa');
      return;
    }

    final yaTieneEleccionValida =
        estado.perfilActivo != null &&
        (estado.perfilActivo!.toLowerCase() != 'alumno' ||
            estado.cursoActivo != null);

    if (yaTieneEleccionValida) {
      context.go('/inicio-con-menu-inferior');
      return;
    }

    if (perfiles.length > 1 ||
        (tienePerfilAlumno && cursosActivos.length > 1)) {
      context.go('/elegir-perfil-y-curso');
      return;
    }

    final perfilUnico = perfiles.isNotEmpty ? perfiles.first : 'alumno';
    final cursoUnico =
        perfilUnico.toLowerCase() == 'alumno' && cursosActivos.isNotEmpty
            ? cursosActivos.first
            : null;

    await notifier.confirmarSeleccion(perfil: perfilUnico, curso: cursoUnico);
    if (!mounted) return;
    context.go('/inicio-con-menu-inferior');
  }

  Future<void> _iniciarFlujoArranque() async {
    setState(() {
      _cargando = true;
      _mensajeSinRed = null;
    });

    final configRepositorio = ref.read(configRepositorioProvider);
    final authRepositorio = ref.read(authRepositorioProvider);

    try {
      final Config config = await configRepositorio.obtenerConfiguracion();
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
        final sesion = await authRepositorio.obtenerMe(token);
        if (!mounted) return;
        await _navegarSegunSesion(sesion);
      } on ErrorSinRed catch (e) {
        if (!mounted) return;
        setState(() {
          _cargando = false;
          _mensajeSinRed = e.mensaje;
        });
      } on ErrorApi catch (e) {
        if (e.codigo == 'sesion_invalida') {
          await _irABienvenidaLimpiandoToken();
          return;
        }
        await _irABienvenidaLimpiandoToken();
      } catch (_) {
        await _irABienvenidaLimpiandoToken();
      }
    } on ErrorSinRed catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _mensajeSinRed = e.mensaje;
      });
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.school_rounded,
                  size: 80,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                if (_mensajeSinRed != null) ...[
                  Text(
                    _mensajeSinRed!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _cargando ? null : _iniciarFlujoArranque,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ] else ...[
                  Text('Cargando...', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
