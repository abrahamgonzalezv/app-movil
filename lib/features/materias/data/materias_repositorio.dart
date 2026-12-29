import '../domain/modelos_materias.dart';

abstract class MateriasRepositorio {
  Future<List<Materia>> obtenerMaterias({
    required int cursoId,
    required String token,
  });

  Future<List<MaterialItem>> obtenerMateriales({
    required int materiaId,
    required String token,
  });

  Future<List<VideoItem>> obtenerVideos({
    required int materiaId,
    required String token,
  });
}
