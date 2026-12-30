import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_api.dart';
import '../../auth/application/sesion_provider.dart';
import '../../auth/data/auth_repositorio_simulado.dart';
import '../../auth/data/sesion_servicio.dart';
import '../../auth/domain/curso.dart';
import '../../auth/presentation/cambiar_contrasena_screen.dart';
import '../../materias/application/materias_provider.dart';
import '../../materias/domain/modelos_materias.dart';
import '../../materias/presentation/detalle_materia_screen.dart';
import '../application/inicio_provider.dart';
import '../domain/modelos_inicio.dart';

class InicioConMenuInferiorScreen extends ConsumerStatefulWidget {
  const InicioConMenuInferiorScreen({super.key});

  @override
  ConsumerState<InicioConMenuInferiorScreen> createState() =>
      _InicioConMenuInferiorScreenState();
}

class _InicioConMenuInferiorScreenState
    extends ConsumerState<InicioConMenuInferiorScreen> {
  int _indiceActual = 0;
  bool _redirigiendoPor401 = false;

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

  int? _resolverCursoId(SesionEstado estado) {
    if (estado.cursoActivo != null) {
      return estado.cursoActivo!.id;
    }
    if (estado.cursosActivos.isNotEmpty) {
      return estado.cursosActivos.first.id;
    }
    return null;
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
      return 'Sin curso asignado';
    }
    return 'Sin curso asignado';
  }

  void _manejar401SiAplica(Object error) {
    if (_redirigiendoPor401 || !mounted) return;
    if (error is ErrorApi &&
        (error.codigoEstado == 401 || error.codigo == 'sesion_invalida')) {
      _redirigiendoPor401 = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.mensaje.isNotEmpty
                  ? error.mensaje
                  : 'Tu sesión expiró. Inicia sesión nuevamente.',
            ),
          ),
        );
        await SesionServicio().cerrarSesion(context, ref);
      });
    }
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

  Widget _construirPestanaInicio(
    BuildContext context,
    SesionEstado estado,
    String perfil,
  ) {
    if (_esPerfilProfesor(perfil)) {
      return Center(
        child: Text(
          'Panel de inicio docente próximamente',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }

    final cursoId = _resolverCursoId(estado);
    if (cursoId == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No tienes un curso activo asignado.'),
        ),
      );
    }

    final token = (estado.usuario != null) ? 'token_simulado_ok' : '';
    final sesionInicio = SesionInicio(cursoId: cursoId, token: token);
    final asyncInicio = ref.watch(inicioAlumnoProvider(sesionInicio));
    final nombreUsuario = estado.usuario?.nombre ?? 'Alumno';
    final cursoActivoTexto = _textoCurso(estado, perfil);

    return asyncInicio.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        _manejar401SiAplica(error);
        final mensaje = error is ErrorApi
            ? error.mensaje
            : 'No se pudo cargar el inicio del curso.';

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42),
                const SizedBox(height: 12),
                Text(mensaje, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      ref.invalidate(inicioAlumnoProvider(sesionInicio)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      },
      data: (InicioAlumno inicio) {
        final ahora = DateTime.now();
        final limite7Dias = ahora.add(const Duration(days: 7));
        final entregasProximas = inicio.entregas.where((e) {
          return !e.vence.isBefore(ahora) && !e.vence.isAfter(limite7Dias);
        }).toList();

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(inicioAlumnoProvider(sesionInicio));
            await ref.read(inicioAlumnoProvider(sesionInicio).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, $nombreUsuario',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text('Curso activo: $cursoActivoTexto'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clase de hoy',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (inicio.claseHoy == null)
                        const Text('Sin clase programada para hoy.')
                      else ...[
                        Text(
                          inicio.claseHoy!.materia,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text('Enlace: ${inicio.claseHoy!.enlace}'),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Acceso a clase disponible próximamente.',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Entrar'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entregas próximos 7 días (${entregasProximas.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (entregasProximas.isEmpty)
                        const Text('No hay entregas en los próximos 7 días.')
                      else
                        ...entregasProximas.map(
                          (e) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.assignment_outlined),
                            title: Text(e.titulo),
                            subtitle: Text(e.materia),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cuestionarios abiertos (${inicio.cuestionarios.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (inicio.cuestionarios.isEmpty)
                        const Text('No hay cuestionarios abiertos.')
                      else
                        ...inicio.cuestionarios.map(
                          (q) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.quiz_outlined),
                            title: Text(q.titulo),
                            subtitle: Text(
                              '${q.materia} · ${q.duracionMin} min',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Avisos sin leer'),
                  trailing: CircleAvatar(
                    radius: 14,
                    child: Text('${inicio.avisosSinLeer}'),
                  ),
                  onTap: () => setState(() => _indiceActual = 3),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _construirPestanaCursos(
    BuildContext context,
    SesionEstado estado,
    String perfil,
  ) {
    final cursoId = _resolverCursoId(estado);
    if (cursoId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _esPerfilProfesor(perfil)
                ? 'No tienes un grupo o curso asignado.'
                : 'No tienes un curso activo asignado.',
          ),
        ),
      );
    }

    final token = (estado.usuario != null) ? 'token_simulado_ok' : '';
    final consulta = ConsultaCurso(cursoId: cursoId, token: token);
    final asyncMaterias = ref.watch(materiasProvider(consulta));

    return asyncMaterias.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        _manejar401SiAplica(error);
        final mensaje = error is ErrorApi
            ? error.mensaje
            : 'No se pudieron cargar las materias.';

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42),
                const SizedBox(height: 12),
                Text(mensaje, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(materiasProvider(consulta)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      },
      data: (List<Materia> materias) {
        if (materias.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No hay materias registradas en este curso.'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(materiasProvider(consulta));
            await ref.read(materiasProvider(consulta).future);
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: materias.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final materia = materias[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.book_outlined),
                  title: Text(materia.nombre),
                  subtitle: Text('ID: ${materia.id}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleMateriaScreen(materia: materia),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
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

    if (index == 0) {
      return _construirPestanaInicio(context, estado, perfil);
    }

    if (index == 1) {
      return _construirPestanaCursos(context, estado, perfil);
    }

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
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CambiarContrasenaScreen(
                          repositorio: AuthRepositorioSimulado(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.lock_reset),
                  label: const Text('Cambiar contraseña'),
                ),
              ),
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

    final cursoId = _resolverCursoId(estado);
    int avisosSinLeer = 0;
    if (!_esPerfilProfesor(perfil) && cursoId != null) {
      final token = (estado.usuario != null) ? 'token_simulado_ok' : '';
      final asyncInicio = ref.watch(
        inicioAlumnoProvider(SesionInicio(cursoId: cursoId, token: token)),
      );
      avisosSinLeer = asyncInicio.asData?.value.avisosSinLeer ?? 0;
    }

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
          (i) {
            final esAvisos = i == 3;
            final iconWidget = esAvisos && avisosSinLeer > 0
                ? Badge(
                    label: Text('$avisosSinLeer'),
                    child: Icon(iconos[i]),
                  )
                : Icon(iconos[i]);
            return BottomNavigationBarItem(
              icon: iconWidget,
              label: etiquetas[i],
            );
          },
        ),
      ),
    );
  }
}
