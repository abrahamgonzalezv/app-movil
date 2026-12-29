import '../../../core/api/api_client.dart';
import '../domain/modelos_materias.dart';
import 'materias_repositorio.dart';

class MateriasRepositorioApi implements MateriasRepositorio {
  MateriasRepositorioApi(this._clienteApi);

  // ignore: unused_field
  final ClienteApi _clienteApi;

  @override
  Future<List<Materia>> obtenerMaterias({
    required int cursoId,
    required String token,
  }) async {
    // TODO: Consumir endpoint real de materias por curso con _clienteApi y token.
    throw UnimplementedError('MateriasRepositorioApi.obtenerMaterias pendiente');
  }

  @override
  Future<List<MaterialItem>> obtenerMateriales({
    required int materiaId,
    required String token,
  }) async {
    // TODO: Consumir endpoint real de materiales con _clienteApi y token.
    throw UnimplementedError('MateriasRepositorioApi.obtenerMateriales pendiente');
  }

  @override
  Future<List<VideoItem>> obtenerVideos({
    required int materiaId,
    required String token,
  }) async {
    // TODO: Consumir endpoint real de videos con _clienteApi y token.
    throw UnimplementedError('MateriasRepositorioApi.obtenerVideos pendiente');
  }
}
