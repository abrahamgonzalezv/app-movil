import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cursos_repositorio_simulado.dart';
import 'visores_material.dart';

class CursosScreen extends ConsumerWidget {
  const CursosScreen({
    super.key,
    this.cursoActivo = 'Curso 1',
  });

  final String cursoActivo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materiasAsync = ref.watch(materiasCursoProvider(cursoActivo));

    return Scaffold(
      appBar: AppBar(title: Text('Cursos · $cursoActivo')),
      body: materiasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No se pudieron cargar las materias.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(materiasCursoProvider(cursoActivo)),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (materias) {
          if (materias.isEmpty) {
            return const Center(
              child: Text('No hay materias en el curso activo.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: materias.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final materia = materias[index];
              return Card(
                child: ListTile(
                  title: Text(materia.nombre),
                  subtitle: Text('Docente: ${materia.profesor}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DetalleMateriaScreen(materia: materia),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DetalleMateriaScreen extends StatelessWidget {
  const DetalleMateriaScreen({super.key, required this.materia});

  final MateriaAlumno materia;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(materia.nombre),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Materiales'),
              Tab(text: 'Videos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TabMateriales(materiaId: materia.id),
            _TabVideos(materiaId: materia.id),
          ],
        ),
      ),
    );
  }
}

class _TabMateriales extends ConsumerWidget {
  const _TabMateriales({required this.materiaId});

  final String materiaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materialesAsync = ref.watch(materialesMateriaProvider(materiaId));
    final repo = ref.read(cursosRepositorioProvider);

    return materialesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Error al cargar los materiales.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () =>
                  ref.invalidate(materialesMateriaProvider(materiaId)),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
      data: (materiales) {
        if (materiales.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aún no hay materiales en esta materia'),
            ),
          );
        }

        final grupos = repo.agruparPorTemaOrdenado(materiales);
        final temas = grupos.keys.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: temas.length,
          itemBuilder: (context, index) {
            final tema = temas[index];
            final items = grupos[tema]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index > 0) const SizedBox(height: 16),
                Text(
                  tema,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...items.map(
                  (item) => Card(
                    child: ListTile(
                      leading: Icon(_iconoPorTipo(item.tipo)),
                      title: Row(
                        children: [
                          Expanded(child: Text(item.titulo)),
                          if (item.esNuevo)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Nuevo',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        '${_etiquetaTipo(item.tipo)} · ${item.fechaPublicacion.day}/${item.fechaPublicacion.month}/${item.fechaPublicacion.year}',
                      ),
                      onTap: () => abrirMaterial(context, item),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  IconData _iconoPorTipo(TipoMaterial tipo) {
    switch (tipo) {
      case TipoMaterial.pdf:
        return Icons.picture_as_pdf;
      case TipoMaterial.imagen:
        return Icons.image;
      case TipoMaterial.word:
        return Icons.description;
      case TipoMaterial.powerpoint:
        return Icons.slideshow;
    }
  }

  String _etiquetaTipo(TipoMaterial tipo) {
    switch (tipo) {
      case TipoMaterial.pdf:
        return 'PDF';
      case TipoMaterial.imagen:
        return 'Imagen';
      case TipoMaterial.word:
        return 'Word';
      case TipoMaterial.powerpoint:
        return 'PowerPoint';
    }
  }
}

class _TabVideos extends ConsumerWidget {
  const _TabVideos({required this.materiaId});

  final String materiaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(videosMateriaProvider(materiaId));

    return videosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: FilledButton(
          onPressed: () => ref.invalidate(videosMateriaProvider(materiaId)),
          child: const Text('Reintentar'),
        ),
      ),
      data: (videos) {
        if (videos.isEmpty) {
          return const Center(
            child: Text('Aún no hay videos en esta materia'),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(video.titulo),
                subtitle: Text('Duración: ${video.duracion}'),
              ),
            );
          },
        );
      },
    );
  }
}
