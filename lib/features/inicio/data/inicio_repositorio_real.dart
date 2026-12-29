import '../domain/modelos_inicio.dart';
import 'inicio_repositorio.dart';

class InicioRepositorioReal implements InicioRepositorio {
  InicioRepositorioReal();

  @override
  Future<InicioAlumno> obtenerInicio({
    required int cursoId,
    required String token,
  }) async {
    // TODO: Consumir GET /api/app/v1/inicio?curso_id=$cursoId con header
    // Authorization: Bearer $token usando tu cliente Dio/ApiClient.
    // TODO: Si la respuesta es 401, lanzar ErrorApi.fromJson(json, codigoEstado: 401)
    // o ErrorApi.respuesta401SesionInvalida().
    throw UnimplementedError('InicioRepositorioReal.obtenerInicio pendiente');
  }
}
