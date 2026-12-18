import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/sesion_servicio.dart';
import '../../auth/domain/curso.dart';
import '../../auth/domain/usuario.dart';

class InicioConMenuInferiorScreen extends ConsumerStatefulWidget {
  final Usuario? usuario;
  final String perfil;
  final Curso? curso;
  final List<Curso> cursos;

  const InicioConMenuInferiorScreen({
    super.key,
    this.usuario,
    this.perfil = 'alumno',
    this.curso,
    this.cursos = const [],
  });

  @override
  ConsumerState<InicioConMenuInferiorScreen> createState() =>
      _InicioConMenuInferiorScreenState();
}

class _InicioConMenuInferiorScreenState
    extends ConsumerState<InicioConMenuInferiorScreen> {
  int _indiceActual = 0;

  bool get _esProfesor => widget.perfil.toLowerCase() == 'profesor';

  List<String> get _etiquetas {
    if (_esProfesor) {
      return const ['Inicio', 'Grupos', 'Calendario', 'Avisos', 'Perfil'];
    }
    return const ['Inicio', 'Cursos', 'Calendario', 'Avisos', 'Perfil'];
  }

  List<IconData> get _iconos {
    if (_esProfesor) {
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

  String get _textoCurso {
    if (widget.curso != null) {
      return widget.curso!.nombre;
    }
    if (widget.cursos.isNotEmpty) {
      return widget.cursos.first.nombre;
    }
    if (_esProfesor) {
      return 'Curso 1';
    }
    return 'Sin curso asignado';
  }

  Widget _construirPestana(BuildContext context, int index) {
    final etiquetas = _etiquetas;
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
    final nombreUsuario = widget.usuario?.nombre ?? 'Usuario';
    final correoUsuario = widget.usuario?.correo;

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
                      Text('Perfil: ${widget.perfil}'),
                      const SizedBox(height: 8),
                      Text('Curso: $_textoCurso'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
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
    final etiquetas = _etiquetas;
    final iconos = _iconos;
    final indiceSeguro = _indiceActual.clamp(0, etiquetas.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(etiquetas[indiceSeguro]),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(child: _construirPestana(context, indiceSeguro)),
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