import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../features/arranque/presentation/arranque_screen.dart';
import '../../../features/arranque/presentation/mantenimiento_o_actualizar_app_screen.dart';
import '../../../features/auth/domain/curso.dart';
import '../../../features/auth/domain/usuario.dart';
import '../../../features/auth/presentation/bienvenida_screen.dart';
import '../../../features/auth/presentation/elegir_perfil_y_curso_screen.dart';
import '../../../features/auth/presentation/iniciar_sesion_screen.dart';
import '../../../features/auth/presentation/inscripcion_no_activa_screen.dart';
import '../../../features/auth/presentation/recuperar_contrasena_screen.dart';
import '../../../features/inicio/presentation/inicio_con_menu_inferior_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/arranque',
  routes: [
    GoRoute(
      path: '/arranque',
      builder: (context, state) => const ArranqueScreen(),
    ),
    GoRoute(
      path: '/mantenimiento-o-actualizar-app',
      builder: (context, state) {
        final datos = state.extra as Map<String, dynamic>?;
        return MantenimientoOActualizarAppScreen(
          tipo: datos?['tipo'] as String? ?? 'mantenimiento',
          mensaje: datos?['mensaje'] as String? ??
              'Estamos realizando tareas de mantenimiento programado.',
        );
      },
    ),
    GoRoute(
      path: '/bienvenida',
      builder: (context, state) => const BienvenidaScreen(),
    ),
    GoRoute(
      path: '/iniciar-sesion',
      builder: (context, state) => const IniciarSesionScreen(),
    ),
    GoRoute(
      path: '/recuperar-contrasena',
      builder: (context, state) => const RecuperarContrasenaScreen(),
    ),
    GoRoute(
      path: '/elegir-perfil-y-curso',
      builder: (context, state) {
        final datos = state.extra as Map<String, dynamic>?;
        return ElegirPerfilYCursoScreen(
          sesion: datos?['sesion'] as SesionMe?,
        );
      },
    ),
    GoRoute(
      path: '/inscripcion-no-activa',
      builder: (context, state) => const InscripcionNoActivaScreen(),
    ),
    GoRoute(
      path: '/inicio-con-menu-inferior',
      builder: (context, state) {
        final datos = state.extra as Map<String, dynamic>?;
        return InicioConMenuInferiorScreen(
          usuario: datos?['usuario'] as Usuario?,
          perfil: datos?['perfil'] as String? ?? 'alumno',
          curso: datos?['curso'] as Curso?,
        );
      },
    ),
    GoRoute(
      path: '/ayuda',
      builder: (context, state) => const _PantallaVacia(titulo: 'Ayuda'),
    ),
    GoRoute(
      path: '/aviso-privacidad',
      builder: (context, state) =>
          const _PantallaVacia(titulo: 'Aviso de privacidad'),
    ),
  ],
);

class _PantallaVacia extends StatelessWidget {
  final String titulo;

  const _PantallaVacia({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: const Center(child: Text('Pantalla en construcción')),
    );
  }
}