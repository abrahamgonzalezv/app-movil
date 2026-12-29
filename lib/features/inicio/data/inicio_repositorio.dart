import '../domain/modelos_inicio.dart';

abstract class InicioRepositorio {
  Future<InicioAlumno> obtenerInicio({
    required int cursoId,
    required String token,
  });
}

