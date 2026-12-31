import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TipoMaterial { pdf, imagen, word, powerpoint }

class MateriaAlumno {
  const MateriaAlumno({
    required this.id,
    required this.nombre,
    required this.profesor,
    required this.cursoActivo,
  });

  final String id;
  final String nombre;
  final String profesor;
  final String cursoActivo;
}

class MaterialAlumno {
  const MaterialAlumno({
    required this.id,
    required this.materiaId,
    required this.titulo,
    required this.tema,
    required this.tipo,
    required this.assetPath,
    required this.fechaPublicacion,
  });

  final String id;
  final String materiaId;
  final String titulo;
  final String tema;
  final TipoMaterial tipo;
  final String assetPath;
  final DateTime fechaPublicacion;

  bool get esNuevo {
    final dias = DateTime.now().difference(fechaPublicacion).inDays;
    return dias >= 0 && dias <= 7;
  }
}

class VideoMateria {
  const VideoMateria({
    required this.id,
    required this.materiaId,
    required this.titulo,
    required this.duracion,
  });

  final String id;
  final String materiaId;
  final String titulo;
  final String duracion;
}

class CursosRepositorioSimulado {
  Future<List<MateriaAlumno>> obtenerMaterias(String cursoActivo) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      MateriaAlumno(
        id: 'mat-1',
        nombre: 'Backend con Java y Spring',
        profesor: 'Ing. Ramírez',
        cursoActivo: cursoActivo,
      ),
      MateriaAlumno(
        id: 'mat-2',
        nombre: 'Materia sin materiales',
        profesor: 'Docente Invitado',
        cursoActivo: cursoActivo,
      ),
    ];
  }

  Future<List<MaterialAlumno>> obtenerMateriales(String materiaId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final ahora = DateTime.now();

    if (materiaId == 'mat-2') {
      return const [];
    }

    return [
      MaterialAlumno(
        id: 'm-1',
        materiaId: 'mat-1',
        titulo: 'Actividad 1.pdf',
        tema: 'Seguridad API',
        tipo: TipoMaterial.pdf,
        assetPath: 'assets/pruebas/actividad_1.pdf',
        fechaPublicacion: ahora.subtract(const Duration(days: 2)),
      ),
      MaterialAlumno(
        id: 'm-2',
        materiaId: 'mat-1',
        titulo: 'Captura de pantalla (7).png',
        tema: 'Seguridad API',
        tipo: TipoMaterial.imagen,
        assetPath: 'assets/pruebas/captura_7.png',
        fechaPublicacion: ahora.subtract(const Duration(days: 5)),
      ),
      MaterialAlumno(
        id: 'm-3',
        materiaId: 'mat-1',
        titulo: 'Practicas.docx',
        tema: 'Fundamentos',
        tipo: TipoMaterial.word,
        // Si tu archivo en assets/pruebas/ es .doc o tiene otro nombre, cámbialo aquí
        assetPath: 'assets/pruebas/Practicas.docx',
        fechaPublicacion: ahora.subtract(const Duration(days: 1)),
      ),
    ];
  }

  Future<List<VideoMateria>> obtenerVideos(String materiaId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (materiaId == 'mat-2') return const [];
    return [
      VideoMateria(
        id: 'v-1',
        materiaId: materiaId,
        titulo: 'Clase grabada: Configuración inicial',
        duracion: '42 min',
      ),
    ];
  }

  Map<String, List<MaterialAlumno>> agruparPorTemaOrdenado(
    List<MaterialAlumno> materiales,
  ) {
    final ordenados = [...materiales]
      ..sort((a, b) => b.fechaPublicacion.compareTo(a.fechaPublicacion));

    final mapa = <String, List<MaterialAlumno>>{};
    for (final item in ordenados) {
      mapa.putIfAbsent(item.tema, () => []).add(item);
    }
    return mapa;
  }
}

final cursosRepositorioProvider = Provider<CursosRepositorioSimulado>(
  (ref) => CursosRepositorioSimulado(),
);

final materiasCursoProvider = FutureProvider.autoDispose
    .family<List<MateriaAlumno>, String>((ref, cursoActivo) {
  return ref.watch(cursosRepositorioProvider).obtenerMaterias(cursoActivo);
});

final materialesMateriaProvider = FutureProvider.autoDispose
    .family<List<MaterialAlumno>, String>((ref, materiaId) {
  return ref.watch(cursosRepositorioProvider).obtenerMateriales(materiaId);
});

final videosMateriaProvider = FutureProvider.autoDispose
    .family<List<VideoMateria>, String>((ref, materiaId) {
  return ref.watch(cursosRepositorioProvider).obtenerVideos(materiaId);
});
