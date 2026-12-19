import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/sesion_provider.dart';
import '../../auth/data/sesion_servicio.dart';
import '../../auth/domain/curso.dart';

class InicioConMenuInferiorScreen extends ConsumerStatefulWidget {
  const InicioConMenuInferiorScreen({super.key});

  @override
  ConsumerState<InicioConMenuInferiorScreen> createState() =>
      _InicioConMenuInferiorScreenState();
}

class _InicioConMenuInferiorScreenState
    extends ConsumerState<InicioConMenuInferiorScreen> {
  int _indiceActual = 0;

  bool _esPerfilProfesor(String perfil) => perfil.toLowerCase() == 'profesor';

  List<String> _etiquetas(String perfil) {
    if (_esPerfilProfesor(perfil)) {
      return const ['Inicio', 'Grupos', 'Calendario', 'Avisos', 'Perfil'];
    }
    return const ['Inicio', 'Cursos', 'Calendario', 'Avisos', 'Perfil'];
  }

  List<IconData> _iconos(String perfil) {
    if (_esPerfilProfesor(perfil)) {
      return const [
        Icons.home_outlined,
        Icons.groups_outlined,
        Icons.calendar_today_outlined,
        Icons.notifications_outlined,
        Icons.person_outline,
      ];
    }
    return const [
      Icons.home_outlined,
      Icons.menu_book_outlined,
      Icons.calendar_today_outlined,
      Icons.notifications_outlined,
      Icons.person_outline,
    ];
  }

  String _textoCurso(SesionEstado estado, String perfil) {
    if (estado.cursoActivo != null) {
      return estado.cursoActivo!.nombre;
    }
    final activos = estado.cursosActivos;
    if (activos.isNotEmpty) {
      return activos.first.nombre;
    }
    if (_esPerfilProfesor(perfil)) {
      return 'Curso 1';
    }
    return 'Sin curso asignado';
  }

  Future<void> _mostrarSelectorPerfil(
    BuildContext context,
    SesionEstado estado,
    SesionNotifier notifier,
  ) async {
    final elegido = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Seleccionar perfil'),
              subtitle: Text('El cambio se guarda sin cerrar sesión'),
            ),
            ...estado.perfiles.map(
              (perfil) => ListTile(
                title: Text(perfil[0].toUpperCase() + perfil.substring(1)),
                trailing: perfil == estado.perfilActivo
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(ctx, perfil),
              ),
            ),
          ],
        ),
      ),
    );

    if (elegido != null && elegido != estado.perfilActivo) {
      await notifier.cambiarPerfil(elegido);
    }
  }

  Future<void> _mostrarSelectorCurso(
    BuildContext context,
    SesionEstado estado,
    SesionNotifier notifier,
  ) async {
    final cursosActivos = estado.cursosActivos;
    final elegido = await showModalBottomSheet<Curso>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Seleccionar curso activo'),
              subtitle: Text('El cambio se guarda sin cerrar sesión'),
            ),
            ...cursosActivos.map(
              (curso) => ListTile(
                title: Text(curso.nombre),
                subtitle: Text('Estado: ${curso.estado}'),
                trailing: curso == estado.cursoActivo
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(ctx, curso),
              ),
            ),
          ],
        ),
      ),
    );

    if (elegido != null && elegido != estado.cursoActivo) {
      await notifier.cambiarCurso(elegido);
    }
  }

  Widget _construirPestana(
    BuildContext context,
    int index,
    SesionEstado estado,
    SesionNotifier notifier,
  ) {
    final perfil = estado.perfilActivo ??
        (estado.perfiles.isNotEmpty ? estado.perfiles.first : 'alumno');
    final etiquetas = _etiquetas(perfil);
    final esPerfil = index == etiquetas.length - 1;

    if (!esPerfil) {
      return Center(
        child: Text(
          'Próximamente',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      );
    }

    final theme = Theme.of(context);
    final nombreUsuario = estado.usuario?.nombre ?? 'Usuario';
    final correoUsuario = estado.usuario?.correo;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Perfil', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 16),
                      Text('Nombre: $nombreUsuario'),
                      if (correoUsuario != null) ...[
                        const SizedBox(height: 8),
                        Text('Correo: $correoUsuario'),
                      ],
                      const SizedBox(height: 8),
                      Text('Perfil: $perfil'),
                      const SizedBox(height: 8),
                      Text('Curso: ${_textoCurso(estado, perfil)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (estado.puedeCambiarPerfil) ...[
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _mostrarSelectorPerfil(context, estado, notifier),
                    icon: const Icon(Icons.switch_account_outlined),
                    label: const Text('Cambiar perfil'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (estado.puedeCambiarCurso) ...[
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _mostrarSelectorCurso(context, estado, notifier),
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Cambiar curso'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: () =>
                      SesionServicio().cerrarSesion(context, ref),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(sesionProvider);
    final notifier = ref.read(sesionProvider.notifier);

    final perfil = estado.perfilActivo ??
        (estado.perfiles.isNotEmpty ? estado.perfiles.first : 'alumno');
    final etiquetas = _etiquetas(perfil);
    final iconos = _iconos(perfil);
    final indiceSeguro = _indiceActual.clamp(0, etiquetas.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(etiquetas[indiceSeguro]),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: _construirPestana(context, indiceSeguro, estado, notifier),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: indiceSeguro,
        onTap: (nuevoIndice) {
          setState(() {
            _indiceActual = nuevoIndice;
          });
        },
        items: List.generate(
          etiquetas.length,
          (i) => BottomNavigationBarItem(
            icon: Icon(iconos[i]),
            label: etiquetas[i],
          ),
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';

// import '../../auth/data/sesion_servicio.dart';
// import '../../auth/domain/curso.dart';
// import '../../auth/domain/usuario.dart';

// class InicioConMenuInferiorScreen extends StatefulWidget {
//   final Usuario? usuario;
//   final String perfil;
//   final Curso? curso;
//   final List<Curso> cursos;

//   const InicioConMenuInferiorScreen({
//     super.key,
//     this.usuario,
//     this.perfil = 'alumno',
//     this.curso,
//     this.cursos = const [],
//   });

//   @override
//   State<InicioConMenuInferiorScreen> createState() =>
//       _InicioConMenuInferiorScreenState();
// }

// class _InicioConMenuInferiorScreenState
//     extends State<InicioConMenuInferiorScreen> {
//   int _indiceActual = 0;

//   bool get _esProfesor => widget.perfil.toLowerCase() == 'profesor';

//   List<String> get _etiquetas {
//     if (_esProfesor) {
//       return const ['Inicio', 'Grupos', 'Calendario', 'Avisos', 'Perfil'];
//     }
//     return const ['Inicio', 'Cursos', 'Calendario', 'Avisos', 'Perfil'];
//   }

//   List<IconData> get _iconos {
//     if (_esProfesor) {
//       return const [
//         Icons.home_outlined,
//         Icons.groups_outlined,
//         Icons.calendar_today_outlined,
//         Icons.notifications_outlined,
//         Icons.person_outline,
//       ];
//     }
//     return const [
//       Icons.home_outlined,
//       Icons.menu_book_outlined,
//       Icons.calendar_today_outlined,
//       Icons.notifications_outlined,
//       Icons.person_outline,
//     ];
//   }

//   String get _textoCurso {
//     if (widget.curso != null) {
//       return widget.curso!.nombre;
//     }
//     if (widget.cursos.isNotEmpty) {
//       return widget.cursos.first.nombre;
//     }
//     if (_esProfesor) {
//       return 'Curso 1';
//     }
//     return 'Sin curso asignado';
//   }

//   Widget _construirPestana(BuildContext context, int index) {
//     final etiquetas = _etiquetas;
//     final esPerfil = index == etiquetas.length - 1;

//     if (!esPerfil) {
//       return Center(
//         child: Text(
//           'Próximamente',
//           style: Theme.of(context).textTheme.headlineSmall,
//         ),
//       );
//     }

//     final theme = Theme.of(context);
//     final nombreUsuario = widget.usuario?.nombre ?? 'Usuario';
//     final correoUsuario = widget.usuario?.correo;

//     return Padding(
//       padding: const EdgeInsets.all(24),
//       child: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 420),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Perfil', style: theme.textTheme.titleLarge),
//                       const SizedBox(height: 16),
//                       Text('Nombre: $nombreUsuario'),
//                       if (correoUsuario != null) ...[
//                         const SizedBox(height: 8),
//                         Text('Correo: $correoUsuario'),
//                       ],
//                       const SizedBox(height: 8),
//                       Text('Perfil: ${widget.perfil}'),
//                       const SizedBox(height: 8),
//                       Text('Curso: $_textoCurso'),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               SizedBox(
//                 height: 48,
//                 child: FilledButton.icon(
//                   onPressed: () => SesionServicio().cerrarSesion(context),
//                   icon: const Icon(Icons.logout),
//                   label: const Text('Cerrar sesión'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final etiquetas = _etiquetas;
//     final iconos = _iconos;
//     final indiceSeguro = _indiceActual.clamp(0, etiquetas.length - 1);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(etiquetas[indiceSeguro]),
//         automaticallyImplyLeading: false,
//       ),
//       body: SafeArea(child: _construirPestana(context, indiceSeguro)),
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         currentIndex: indiceSeguro,
//         onTap: (nuevoIndice) {
//           setState(() {
//             _indiceActual = nuevoIndice;
//           });
//         },
//         items: List.generate(
//           etiquetas.length,
//           (i) => BottomNavigationBarItem(
//             icon: Icon(iconos[i]),
//             label: etiquetas[i],
//           ),
//         ),
//       ),
//     );
//   }
// }