import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_api.dart';
import '../../../core/providers/repositorios_provider.dart';
import '../domain/modelos_inicio.dart';

class SesionInicio {
  const SesionInicio({
    required this.cursoId,
    required this.token,
  });

  final int cursoId;
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SesionInicio &&
          runtimeType == other.runtimeType &&
          cursoId == other.cursoId &&
          token == other.token;

  @override
  int get hashCode => Object.hash(cursoId, token);
}

final inicioAlumnoProvider =
    FutureProvider.family<InicioAlumno, SesionInicio>((ref, sesion) async {
  final repo = ref.watch(inicioRepositorioProvider);
  try {
    return await repo.obtenerInicio(
      cursoId: sesion.cursoId,
      token: sesion.token,
    );
  } on ErrorApi {
    rethrow;
  }
});
