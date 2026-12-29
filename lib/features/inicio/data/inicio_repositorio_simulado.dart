import '../../../core/api/error_api.dart';
import '../domain/modelos_inicio.dart';
import 'inicio_repositorio.dart';

class InicioRepositorioSimulado implements InicioRepositorio {
  @override
  Future<InicioAlumno> obtenerInicio({
    required int cursoId,
    required String token,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (token.trim().isEmpty || token == 'sesion_invalida') {
      throw ErrorApi.respuesta401SesionInvalida();
    }

    final ahora = DateTime.now();
    final offset = _formatoOffset(ahora);

    if (cursoId == 99) {
      return InicioAlumno(
        claseHoy: null,
        entregas: const [],
        cuestionarios: const [],
        avisosSinLeer: 0,
        avisos: const [],
      );
    }

    final inicioClase = DateTime(ahora.year, ahora.month, ahora.day, 19, 0);
    final finClase = DateTime(ahora.year, ahora.month, ahora.day, 20, 30);
    final venceEntrega = ahora.add(const Duration(days: 2));
    final cierraQuiz = ahora.add(const Duration(days: 4));

    if (cursoId == 2 || cursoId == 102) {
      final inicioCursoSecundario =
          DateTime(ahora.year, ahora.month, ahora.day, 21, 0);
      final finCursoSecundario =
          DateTime(ahora.year, ahora.month, ahora.day, 22, 30);

      return InicioAlumno.fromJson({
        'clase_hoy': {
          'materia': 'Redacción académica',
          'inicio': '${_isoLocal(inicioCursoSecundario)}$offset',
          'fin': '${_isoLocal(finCursoSecundario)}$offset',
          'enlace': 'https://meet.ejemplo.local/clase-$cursoId',
        },
        'entregas': [
          {
            'id': cursoId * 100 + 1,
            'titulo': 'Ensayo argumentativo: borrador final',
            'materia': 'Redacción académica',
            'vence':
                '${_isoLocal(venceEntrega.add(const Duration(days: 1)))}$offset',
          },
          {
            'id': cursoId * 100 + 2,
            'titulo': 'Ficha bibliográfica APA',
            'materia': 'Filosofía',
            'vence':
                '${_isoLocal(venceEntrega.add(const Duration(days: 3)))}$offset',
          },
        ],
        'cuestionarios': [
          {
            'id': cursoId * 100 + 11,
            'titulo': 'Parcial 1: Corrientes filosóficas',
            'materia': 'Filosofía',
            'cierra':
                '${_isoLocal(cierraQuiz.add(const Duration(days: 2)))}$offset',
            'duracion_min': 30,
            'intentos': 1,
          },
          {
            'id': cursoId * 100 + 12,
            'titulo': 'Repaso rápido de conectores',
            'materia': 'Redacción académica',
            'cierra':
                '${_isoLocal(cierraQuiz.add(const Duration(days: 5)))}$offset',
            'duracion_min': 15,
            'intentos': 2,
          },
        ],
        'avisos_sin_leer': 2,
        'avisos': [
          {
            'id': cursoId * 100 + 21,
            'titulo': 'Cambio de aula virtual para la sesión de Redacción',
            'fecha':
                '${_isoLocal(ahora.subtract(const Duration(hours: 2)))}$offset',
          },
          {
            'id': cursoId * 100 + 22,
            'titulo': 'Rúbrica actualizada para el ensayo argumentativo',
            'fecha':
                '${_isoLocal(ahora.subtract(const Duration(days: 1)))}$offset',
          },
        ],
      });
    }

    return InicioAlumno.fromJson({
      'clase_hoy': {
        'materia': 'Backend con Java y Spring',
        'inicio': '${_isoLocal(inicioClase)}$offset',
        'fin': '${_isoLocal(finClase)}$offset',
        'enlace': 'https://meet.ejemplo.local/clase-$cursoId',
      },
      'entregas': [
        {
          'id': 101,
          'titulo': 'API REST con autenticación JWT',
          'materia': 'Backend con Java y Spring',
          'vence': '${_isoLocal(venceEntrega)}$offset',
        },
        {
          'id': 102,
          'titulo': 'Diagrama de secuencia y contratos',
          'materia': 'Arquitectura de Microservicios',
          'vence':
              '${_isoLocal(venceEntrega.add(const Duration(days: 1)))}$offset',
        },
      ],
      'cuestionarios': [
        {
          'id': 201,
          'titulo': 'Evaluación rápida: HTTP, estados y CORS',
          'materia': 'Backend con Java y Spring',
          'cierra': '${_isoLocal(cierraQuiz)}$offset',
          'duracion_min': 20,
          'intentos': 2,
        },
      ],
      'avisos_sin_leer': 1,
      'avisos': [
        {
          'id': 301,
          'titulo': 'Se publicó la guía de laboratorio para esta semana',
          'fecha':
              '${_isoLocal(ahora.subtract(const Duration(hours: 5)))}$offset',
        },
      ],
    });
  }

  String _isoLocal(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$y-$m-${d}T$h:$min:$s';
  }

  String _formatoOffset(DateTime dt) {
    final offset = dt.timeZoneOffset;
    final signo = offset.isNegative ? '-' : '+';
    final horas = offset.inHours.abs().toString().padLeft(2, '0');
    final minutos = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return '$signo$horas:$minutos';
  }
}
