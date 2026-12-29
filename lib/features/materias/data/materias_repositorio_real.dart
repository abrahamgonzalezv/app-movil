import '../domain/modelos_materias.dart';
import 'materias_repositorio.dart';

class MateriasRepositorioReal implements MateriasRepositorio {
  MateriasRepositorioReal();

  @override
  Future<List<Materia>> obtenerMaterias({
    required int cursoId,
    required String token,
  }) async {
    // TODO: GET /api/app/v1/materias?curso_id=$cursoId con Authorization: Bearer $token.
    // TODO: Manejar 401 con ErrorApi.respuesta401SesionInvalida().
    throw UnimplementedError('MateriasRepositorioReal.obtenerMaterias pendiente');
  }

  @override
  Future<List<MaterialItem>> obtenerMateriales({
    required int materiaId,
    required String token,
  }) async {
    // TODO: GET /api/app/v1/materiales?materia_id=$materiaId con Authorization: Bearer $token.
    // TODO: Manejar 401 con ErrorApi.respuesta401SesionInvalida().
    throw UnimplementedError('MateriasRepositorioReal.obtenerMateriales pendiente');
  }

  @override
  Future<List<VideoItem>> obtenerVideos({
    required int materiaId,
    required String token,
  }) async {
    // TODO: GET /api/app/v1/videos?materia_id=$materiaId con Authorization: Bearer $token.
    // TODO: Manejar 401 con ErrorApi.respuesta401SesionInvalida().
    throw UnimplementedError('MateriasRepositorioReal.obtenerVideos pendiente');
  }
}
