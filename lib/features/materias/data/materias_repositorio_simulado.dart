import '../../../core/api/error_api.dart';
import '../domain/modelos_materias.dart';
import 'materias_repositorio.dart';

class MateriasRepositorioSimulado implements MateriasRepositorio {
  static const String _rutaPdfPrueba =
      'assets/pruebas/Actividad 1 \u2013 App m\u00f3vil entorno, .pdf';
  static const String _rutaImagenPrueba =
      'assets/pruebas/Captura de pantalla (7).png';

  static const String _urlDocxPrueba =
      'https://file-examples.com/storage/fe68c1b7c6662c5a6c7b3b7/2017/02/file-sample_100kB.doc';
  static const String _urlPptxPrueba =
      'https://file-examples.com/storage/fe68c1b7c6662c5a6c7b3b7/2017/08/file_example_PPT_250kB.ppt';

  static const Map<int, List<Materia>> _materiasPorCurso = {
    101: [
      Materia(id: 1011, nombre: 'Historia universal'),
      Materia(id: 1012, nombre: 'Redacción académica'),
      Materia(id: 1013, nombre: 'Filosofía'),
    ],
    102: [
      Materia(id: 1021, nombre: 'Historia universal'),
      Materia(id: 1022, nombre: 'Redacción académica'),
      Materia(id: 1023, nombre: 'Filosofía'),
    ],
    2: [
      Materia(id: 201, nombre: 'Historia universal'),
      Materia(id: 202, nombre: 'Redacción académica'),
      Materia(id: 203, nombre: 'Filosofía'),
    ],
    11: [
      Materia(id: 1101, nombre: 'Historia universal'),
      Materia(id: 1102, nombre: 'Redacción académica'),
      Materia(id: 1103, nombre: 'Filosofía'),
    ],
  };

  @override
  Future<List<Materia>> obtenerMaterias({
    required int cursoId,
    required String token,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _validarSesion(token);

    if (cursoId == 99) {
      return const [];
    }

    return _materiasPorCurso[cursoId] ??
        const [
          Materia(id: 101, nombre: 'Historia universal'),
          Materia(id: 102, nombre: 'Redacción académica'),
          Materia(id: 103, nombre: 'Filosofía'),
        ];
  }

  bool _esCursoSecundario(int materiaId) {
    return (materiaId >= 1020 && materiaId < 1030) ||
        (materiaId >= 200 && materiaId < 300);
  }

  @override
  Future<List<MaterialItem>> obtenerMateriales({
    required int materiaId,
    required String token,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _validarSesion(token);

    final ahora = DateTime.now();
    final esSecundario = _esCursoSecundario(materiaId);
    final prefijo = esSecundario ? 'Curso B · ' : 'Curso A · ';
    final offsetDias = (materiaId % 3) * 2;

    return [
      MaterialItem(
        id: materiaId * 10 + 1,
        titulo: '${prefijo}Guía de lectura y rúbrica',
        tema: 'Unidad 1',
        tipo: 'pdf',
        url: _rutaPdfPrueba,
        fecha: ahora.subtract(Duration(days: 2 + offsetDias)),
      ),
      MaterialItem(
        id: materiaId * 10 + 2,
        titulo: '${prefijo}Esquema conceptual de referencia',
        tema: 'Unidad 1',
        tipo: 'imagen',
        url: _rutaImagenPrueba,
        fecha: ahora.subtract(Duration(days: 14 + offsetDias)),
      ),
      MaterialItem(
        id: materiaId * 10 + 3,
        titulo: '${prefijo}Plantilla de reporte y citas',
        tema: 'Unidad 2',
        tipo: 'word',
        url: _urlDocxPrueba,
        fecha: ahora.subtract(Duration(days: 4 + offsetDias)),
      ),
      MaterialItem(
        id: materiaId * 10 + 4,
        titulo: '${prefijo}Presentación de síntesis',
        tema: 'Unidad 2',
        tipo: 'powerpoint',
        url: _urlPptxPrueba,
        fecha: ahora.subtract(Duration(days: 22 + offsetDias)),
      ),
      MaterialItem(
        id: materiaId * 10 + 5,
        titulo: '${prefijo}Cuadernillo de ejercicios',
        tema: 'Unidad 1',
        tipo: 'pdf',
        url: _rutaPdfPrueba,
        fecha: ahora.subtract(Duration(days: 1 + offsetDias)),
      ),
    ];
  }

  @override
  Future<List<VideoItem>> obtenerVideos({
    required int materiaId,
    required String token,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _validarSesion(token);

    final ahora = DateTime.now();
    final esSecundario = _esCursoSecundario(materiaId);
    final idsYoutube = esSecundario
        ? const ['M7lc1UVf-VE', 'ysz5S6PUM-U', 'jNQXAC9IVRw']
        : const ['dQw4w9WgXcQ', 'aqz-KE-bpKQ', '9bZkp7q19f0'];

    return [
      VideoItem(
        id: materiaId * 100 + 1,
        titulo: 'Introducción y panorama general',
        tema: 'Unidad 1',
        fuente: 'youtube',
        youtubeId: idsYoutube[0],
        duracionSeg: 540,
        fecha: ahora.subtract(const Duration(days: 2)),
      ),
      VideoItem(
        id: materiaId * 100 + 2,
        titulo: 'Análisis de casos prácticos',
        tema: 'Unidad 1',
        fuente: 'youtube',
        youtubeId: idsYoutube[1],
        duracionSeg: 940,
        fecha: ahora.subtract(const Duration(days: 15)),
      ),
      VideoItem(
        id: materiaId * 100 + 3,
        titulo: 'Repaso para evaluación final',
        tema: 'Unidad 2',
        fuente: 'youtube',
        youtubeId: idsYoutube[2],
        duracionSeg: 1215,
        fecha: ahora.subtract(const Duration(days: 5)),
      ),
    ];
  }

  void _validarSesion(String token) {
    if (token.trim().isEmpty || token == 'sesion_invalida') {
      throw ErrorApi.respuesta401SesionInvalida();
    }
  }
}
