import 'package:go_router/go_router.dart';
import '../../features/arranque/arranque_screen.dart';
import '../../features/arranque/mantenimiento_o_actualizar_app_screen.dart';
import '../../features/auth/bienvenida_screen.dart';
import '../../features/auth/elegir_perfil_y_curso_screen.dart';
import '../../features/auth/iniciar_sesion_screen.dart';
import '../../features/auth/inscripcion_no_activa_screen.dart';
import '../../features/auth/recuperar_contrasena_screen.dart';
import '../../features/inicio/inicio_con_menu_inferior_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/arranque',
  routes: [
    GoRoute(
      path: '/arranque',
      builder: (context, state) => const ArranqueScreen(),
    ),
    GoRoute(
      path: '/mantenimiento-o-actualizar-app',
      builder: (context, state) => const MantenimientoOActualizarAppScreen(),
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
      builder: (context, state) => const ElegirPerfilYCursoScreen(),
    ),
    GoRoute(
      path: '/inscripcion-no-activa',
      builder: (context, state) => const InscripcionNoActivaScreen(),
    ),
    GoRoute(
      path: '/inicio-con-menu-inferior',
      builder: (context, state) => const InicioConMenuInferiorScreen(),
    ),
  ],
);