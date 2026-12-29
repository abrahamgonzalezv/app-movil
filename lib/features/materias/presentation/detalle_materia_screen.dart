import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_api.dart';
import '../../auth/application/sesion_provider.dart';
import '../../auth/data/sesion_servicio.dart';
import '../application/materias_provider.dart';
import '../domain/modelos_materias.dart';

class DetalleMateriaScreen extends ConsumerStatefulWidget {
  const DetalleMateriaScreen({
    super.key,
    required this.materia,
  });

  final Materia materia;

  @override
  ConsumerState<DetalleMateriaScreen> createState() =>
      _DetalleMateriaScreenState();
}

class _DetalleMateriaScreenState extends ConsumerState<DetalleMateriaScreen> {
  bool _redirigiendoPor401 = false;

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

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(sesionProvider);
    final token = (estado.usuario != null) ? 'token_simulado_ok' : '';
    final consultaMateria = ConsultaMateria(
      materiaId: widget.materia.id,
      token: token,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.materia.nombre),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.description_outlined), text: 'Materiales'),
              Tab(icon: Icon(Icons.play_circle_outline), text: 'Videos'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _PestanaMateriales(
                consulta: consultaMateria,
                onError401: _manejar401SiAplica,
              ),
              _PestanaVideos(
                consulta: consultaMateria,
                onError401: _manejar401SiAplica,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PestanaMateriales extends ConsumerWidget {
  const _PestanaMateriales({
    required this.consulta,
    required this.onError401,
  });

  final ConsultaMateria consulta;
  final void Function(Object error) onError401;

  IconData _iconoPorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'imagen':
        return Icons.image_outlined;
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'word':
        return Icons.article_outlined;
      case 'powerpoint':
        return Icons.slideshow_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMateriales = ref.watch(materialesProvider(consulta));

    return asyncMateriales.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        onError401(error);
        final mensaje = error is ErrorApi
            ? error.mensaje
            : 'No se pudieron cargar los materiales.';
        return _EstadoError(
          mensaje: mensaje,
          onReintentar: () => ref.invalidate(materialesProvider(consulta)),
        );
      },
      data: (List<MaterialItem> materiales) {
        if (materiales.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No hay materiales disponibles para esta materia.'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(materialesProvider(consulta));
            await ref.read(materialesProvider(consulta).future);
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: materiales.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final item = materiales[i];
              final esImagen = item.tipo.toLowerCase() == 'imagen';

              return Card(
                child: ListTile(
                  leading: Icon(_iconoPorTipo(item.tipo)),
                  title: Row(
                    children: [
                      Expanded(child: Text(item.titulo)),
                      if (item.esNuevo) ...[
                        const SizedBox(width: 8),
                        const _BadgeNuevo(),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${item.tema} · ${item.tipo.toUpperCase()}',
                  ),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _abrirMaterial(context, item, esImagen),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _abrirMaterial(
    BuildContext context,
    MaterialItem item,
    bool esImagen,
  ) {
    final esAssetLocal = item.url.startsWith('assets/');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.titulo,
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  if (item.esNuevo) ...[
                    const SizedBox(width: 8),
                    const _BadgeNuevo(),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tema: ${item.tema} · Tipo: ${item.tipo}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (esImagen && esAssetLocal)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    item.url,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No se pudo cargar la imagen local.'),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Recurso: ${item.url}'),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PestanaVideos extends ConsumerWidget {
  const _PestanaVideos({
    required this.consulta,
    required this.onError401,
  });

  final ConsultaMateria consulta;
  final void Function(Object error) onError401;

  String _formatearDuracion(int segundos) {
    final mins = segundos ~/ 60;
    final segs = segundos % 60;
    return '${mins.toString().padLeft(2, '0')}:${segs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncVideos = ref.watch(videosProvider(consulta));

    return asyncVideos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) {
        onError401(error);
        final mensaje = error is ErrorApi
            ? error.mensaje
            : 'No se pudieron cargar los videos.';
        return _EstadoError(
          mensaje: mensaje,
          onReintentar: () => ref.invalidate(videosProvider(consulta)),
        );
      },
      data: (List<VideoItem> videos) {
        if (videos.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No hay videos disponibles para esta materia.'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(videosProvider(consulta));
            await ref.read(videosProvider(consulta).future);
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: videos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final video = videos[i];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.smart_display_outlined),
                  title: Row(
                    children: [
                      Expanded(child: Text(video.titulo)),
                      if (video.esNuevo) ...[
                        const SizedBox(width: 8),
                        const _BadgeNuevo(),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${video.tema} · ${_formatearDuracion(video.duracionSeg)} · ${video.fuente}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Video (${video.fuente}): ${video.youtubeId}',
                        ),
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
}

class _BadgeNuevo extends StatelessWidget {
  const _BadgeNuevo();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Nuevo',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _EstadoError extends StatelessWidget {
  const _EstadoError({
    required this.mensaje,
    required this.onReintentar,
  });

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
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
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
