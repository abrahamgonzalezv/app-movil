import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_api.dart';
import '../../../core/providers/repositorios_provider.dart';
import '../domain/modelos_materias.dart';

class ConsultaCurso {
  const ConsultaCurso({
    required this.cursoId,
    required this.token,
  });

  final int cursoId;
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsultaCurso &&
          runtimeType == other.runtimeType &&
          cursoId == other.cursoId &&
          token == other.token;

  @override
  int get hashCode => Object.hash(cursoId, token);
}

class ConsultaMateria {
  const ConsultaMateria({
    required this.materiaId,
    required this.token,
  });

  final int materiaId;
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsultaMateria &&
          runtimeType == other.runtimeType &&
          materiaId == other.materiaId &&
          token == other.token;

  @override
  int get hashCode => Object.hash(materiaId, token);
}

final materiasProvider =
    FutureProvider.family<List<Materia>, ConsultaCurso>((ref, consulta) async {
  final repo = ref.watch(materiasRepositorioProvider);
  try {
    return await repo.obtenerMaterias(
      cursoId: consulta.cursoId,
      token: consulta.token,
    );
  } on ErrorApi {
    rethrow;
  }
});

final materialesProvider =
    FutureProvider.family<List<MaterialItem>, ConsultaMateria>(
        (ref, consulta) async {
  final repo = ref.watch(materiasRepositorioProvider);
  try {
    return await repo.obtenerMateriales(
      materiaId: consulta.materiaId,
      token: consulta.token,
    );
  } on ErrorApi {
    rethrow;
  }
});

final videosProvider =
    FutureProvider.family<List<VideoItem>, ConsultaMateria>((ref, consulta) async {
  final repo = ref.watch(materiasRepositorioProvider);
  try {
    return await repo.obtenerVideos(
      materiaId: consulta.materiaId,
      token: consulta.token,
    );
  } on ErrorApi {
    rethrow;
  }
});
