import '../../../core/api/api_client.dart';
import '../domain/modelos_inicio.dart';
import 'inicio_repositorio.dart';

class InicioRepositorioApi implements InicioRepositorio {
  InicioRepositorioApi(this._clienteApi);

  // ignore: unused_field
  final ClienteApi _clienteApi;

  @override
  Future<InicioAlumno> obtenerInicio({
    required int cursoId,
    required String token,
  }) async {
    // TODO: Consumir endpoint real de inicio del alumno con _clienteApi y token.
    throw UnimplementedError('InicioRepositorioApi.obtenerInicio pendiente');
  }
}
