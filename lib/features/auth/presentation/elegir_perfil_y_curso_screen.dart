import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/sesion_provider.dart';
import '../data/sesion_servicio.dart';
import '../domain/curso.dart';

class ElegirPerfilYCursoScreen extends ConsumerStatefulWidget {
  const ElegirPerfilYCursoScreen({super.key});

  @override
  ConsumerState<ElegirPerfilYCursoScreen> createState() =>
      _ElegirPerfilYCursoScreenState();
}

class _ElegirPerfilYCursoScreenState
    extends ConsumerState<ElegirPerfilYCursoScreen> {
  String? _perfilSeleccionado;
  Curso? _cursoSeleccionado;
  bool _inicializado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado) return;
    final estado = ref.read(sesionProvider);
    final perfiles =
        estado.perfiles.isNotEmpty ? estado.perfiles : const ['alumno'];
    final cursosActivos = estado.cursosActivos;

    _perfilSeleccionado = estado.perfilActivo ?? perfiles.first;
    _cursoSeleccionado = estado.cursoActivo ??
        (cursosActivos.isNotEmpty ? cursosActivos.first : null);
    _inicializado = true;
  }

  Future<void> _continuar() async {
    final estado = ref.read(sesionProvider);
    final perfiles =
        estado.perfiles.isNotEmpty ? estado.perfiles : const ['alumno'];
    final cursosActivos = estado.cursosActivos;

    final perfil = _perfilSeleccionado ?? perfiles.first;
    final esAlumno = perfil.toLowerCase() == 'alumno';

    if (esAlumno && cursosActivos.isEmpty) {
      context.go('/inscripcion-no-activa');
      return;
    }

    final cursoElegido = esAlumno
        ? (_cursoSeleccionado ??
              (cursosActivos.isNotEmpty ? cursosActivos.first : null))
        : null;

    await ref.read(sesionProvider.notifier).confirmarSeleccion(
          perfil: perfil,
          curso: cursoElegido,
        );
    if (!mounted) return;
    context.go('/inicio-con-menu-inferior');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final estado = ref.watch(sesionProvider);
    final perfiles =
        estado.perfiles.isNotEmpty ? estado.perfiles : const ['alumno'];
    final cursosActivos = estado.cursosActivos;

    final requiereElegirPerfil = perfiles.length > 1;
    final esAlumno =
        (_perfilSeleccionado ?? perfiles.first).toLowerCase() == 'alumno';
    final requiereElegirCurso = esAlumno && cursosActivos.length > 1;

    final puedeContinuar =
        (!requiereElegirPerfil || _perfilSeleccionado != null) &&
        (!requiereElegirCurso || _cursoSeleccionado != null);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Elegir perfil y curso'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => SesionServicio().cerrarSesion(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (estado.usuario != null) ...[
                    Text(
                      'Hola, ${estado.usuario!.nombre}',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (requiereElegirPerfil) ...[
                    Text(
                      'Selecciona tu perfil',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...perfiles.map(
                      (perfil) => RadioListTile<String>(
                        title: Text(
                          perfil[0].toUpperCase() + perfil.substring(1),
                        ),
                        value: perfil,
                        groupValue: _perfilSeleccionado,
                        onChanged: (valor) {
                          setState(() {
                            _perfilSeleccionado = valor;
                            if (valor?.toLowerCase() == 'alumno' &&
                                _cursoSeleccionado == null &&
                                cursosActivos.isNotEmpty) {
                              _cursoSeleccionado = cursosActivos.first;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (requiereElegirCurso) ...[
                    Text(
                      'Selecciona un curso activo',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...cursosActivos.map(
                      (curso) => RadioListTile<Curso>(
                        title: Text(curso.nombre),
                        subtitle: Text('Estado: ${curso.estado}'),
                        value: curso,
                        groupValue: _cursoSeleccionado,
                        onChanged: (valor) {
                          setState(() {
                            _cursoSeleccionado = valor;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!requiereElegirPerfil && !requiereElegirCurso) ...[
                    Text(
                      'Perfil: ${_perfilSeleccionado ?? perfiles.first}',
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (cursosActivos.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Curso: ${cursosActivos.first.nombre}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: puedeContinuar ? _continuar : null,
                      child: const Text('Continuar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}




// import 'package:flutter/material.dart';

// import 'package:go_router/go_router.dart';

// import '../data/sesion_servicio.dart';

// import '../domain/curso.dart';

// import '../domain/usuario.dart';

// class ElegirPerfilYCursoScreen extends StatefulWidget {
//   final SesionMe? sesion;

//   const ElegirPerfilYCursoScreen({super.key, this.sesion});

//   @override
//   State<ElegirPerfilYCursoScreen> createState() =>
//       _ElegirPerfilYCursoScreenState();
// }

// class _ElegirPerfilYCursoScreenState extends State<ElegirPerfilYCursoScreen> {
//   String? _perfilSeleccionado;

//   Curso? _cursoSeleccionado;

//   List<String> get _perfiles => widget.sesion?.perfiles.isNotEmpty == true
//       ? widget.sesion!.perfiles
//       : const ['alumno'];

//   List<Curso> get _cursosActivos => (widget.sesion?.cursos ?? const [])
//       .where((c) => c.estado.toLowerCase() == 'activa')
//       .toList();

//   bool get _requiereElegirPerfil => _perfiles.length > 1;

//   bool get _esPerfilAlumnoSeleccionado =>
//       (_perfilSeleccionado ?? _perfiles.first).toLowerCase() == 'alumno';

//   bool get _requiereElegirCurso =>
//       _esPerfilAlumnoSeleccionado && _cursosActivos.length > 1;

//   @override
//   void initState() {
//     super.initState();

//     _perfilSeleccionado = _perfiles.first;

//     if (_cursosActivos.isNotEmpty) {
//       _cursoSeleccionado = _cursosActivos.first;
//     }
//   }

//   void _continuar() {
//     final perfil = _perfilSeleccionado ?? _perfiles.first;

//     final esAlumno = perfil.toLowerCase() == 'alumno';

//     if (esAlumno && _cursosActivos.isEmpty) {
//       context.go('/inscripcion-no-activa');

//       return;
//     }

//     final cursoElegido = esAlumno
//         ? (_cursoSeleccionado ??
//               (_cursosActivos.isNotEmpty ? _cursosActivos.first : null))
//         : null;

//     context.go(
//       '/inicio-con-menu-inferior',

//       extra: {
//         'usuario': widget.sesion?.usuario,

//         'perfil': perfil,

//         'curso': cursoElegido,
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     final puedeContinuar =
//         (!_requiereElegirPerfil || _perfilSeleccionado != null) &&
//         (!_requiereElegirCurso || _cursoSeleccionado != null);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Elegir perfil y curso'),

//         actions: [
//           IconButton(
//             tooltip: 'Cerrar sesión',

//             icon: const Icon(Icons.logout),

//             onPressed: () => SesionServicio().cerrarSesion(context),
//           ),
//         ],
//       ),

//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24),

//           child: Center(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),

//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,

//                 crossAxisAlignment: CrossAxisAlignment.stretch,

//                 children: [
//                   if (widget.sesion?.usuario != null) ...[
//                     Text(
//                       'Hola, ${widget.sesion!.usuario.nombre}',

//                       style: theme.textTheme.titleLarge,
//                     ),

//                     const SizedBox(height: 16),
//                   ],

//                   if (_requiereElegirPerfil) ...[
//                     Text(
//                       'Selecciona tu perfil',

//                       style: theme.textTheme.titleMedium,
//                     ),

//                     const SizedBox(height: 8),

//                     ..._perfiles.map(
//                       (perfil) => RadioListTile<String>(
//                         title: Text(
//                           perfil[0].toUpperCase() + perfil.substring(1),
//                         ),

//                         value: perfil,

//                         groupValue: _perfilSeleccionado,

//                         onChanged: (valor) {
//                           setState(() {
//                             _perfilSeleccionado = valor;

//                             if (valor?.toLowerCase() == 'alumno' &&
//                                 _cursoSeleccionado == null &&
//                                 _cursosActivos.isNotEmpty) {
//                               _cursoSeleccionado = _cursosActivos.first;
//                             }
//                           });
//                         },
//                       ),
//                     ),

//                     const SizedBox(height: 16),
//                   ],

//                   if (_requiereElegirCurso) ...[
//                     Text(
//                       'Selecciona un curso activo',

//                       style: theme.textTheme.titleMedium,
//                     ),

//                     const SizedBox(height: 8),

//                     ..._cursosActivos.map(
//                       (curso) => RadioListTile<Curso>(
//                         title: Text(curso.nombre),

//                         subtitle: Text('Estado: ${curso.estado}'),

//                         value: curso,

//                         groupValue: _cursoSeleccionado,

//                         onChanged: (valor) {
//                           setState(() {
//                             _cursoSeleccionado = valor;
//                           });
//                         },
//                       ),
//                     ),

//                     const SizedBox(height: 16),
//                   ],

//                   if (!_requiereElegirPerfil && !_requiereElegirCurso) ...[
//                     Text(
//                       'Perfil: ${_perfilSeleccionado ?? _perfiles.first}',

//                       style: theme.textTheme.bodyLarge,
//                     ),

//                     if (_cursosActivos.isNotEmpty) ...[
//                       const SizedBox(height: 8),

//                       Text(
//                         'Curso: ${_cursosActivos.first.nombre}',

//                         style: theme.textTheme.bodyLarge,
//                       ),
//                     ],

//                     const SizedBox(height: 16),
//                   ],

//                   const SizedBox(height: 8),

//                   SizedBox(
//                     height: 48,

//                     child: FilledButton(
//                       onPressed: puedeContinuar ? _continuar : null,

//                       child: const Text('Continuar'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
