class ClaseHoy {
  const ClaseHoy({
    required this.materia,
    required this.inicio,
    required this.fin,
    required this.enlace,
  });

  final String materia;
  final DateTime inicio;
  final DateTime fin;
  final String enlace;

  factory ClaseHoy.fromJson(Map<String, dynamic> json) => ClaseHoy(
        materia: json['materia'] as String,
        inicio: DateTime.parse(json['inicio'] as String),
        fin: DateTime.parse(json['fin'] as String),
        enlace: json['enlace'] as String,
      );
}

class EntregaItem {
  const EntregaItem({
    required this.id,
    required this.titulo,
    required this.materia,
    required this.vence,
  });

  final int id;
  final String titulo;
  final String materia;
  final DateTime vence;

  factory EntregaItem.fromJson(Map<String, dynamic> json) => EntregaItem(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        materia: json['materia'] as String,
        vence: DateTime.parse(json['vence'] as String),
      );
}

class CuestionarioItem {
  const CuestionarioItem({
    required this.id,
    required this.titulo,
    required this.materia,
    required this.cierra,
    required this.duracionMin,
    required this.intentos,
  });

  final int id;
  final String titulo;
  final String materia;
  final DateTime cierra;
  final int duracionMin;
  final int intentos;

  factory CuestionarioItem.fromJson(Map<String, dynamic> json) =>
      CuestionarioItem(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        materia: json['materia'] as String,
        cierra: DateTime.parse(json['cierra'] as String),
        duracionMin: json['duracion_min'] as int,
        intentos: json['intentos'] as int,
      );
}

class AvisoItem {
  const AvisoItem({
    required this.id,
    required this.titulo,
    required this.fecha,
  });

  final int id;
  final String titulo;
  final DateTime fecha;

  factory AvisoItem.fromJson(Map<String, dynamic> json) => AvisoItem(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        fecha: DateTime.parse(json['fecha'] as String),
      );
}

class InicioAlumno {
  const InicioAlumno({
    required this.claseHoy,
    required this.entregas,
    required this.cuestionarios,
    required this.avisosSinLeer,
    required this.avisos,
  });

  final ClaseHoy? claseHoy;
  final List<EntregaItem> entregas;
  final List<CuestionarioItem> cuestionarios;
  final int avisosSinLeer;
  final List<AvisoItem> avisos;

  factory InicioAlumno.fromJson(Map<String, dynamic> json) => InicioAlumno(
        claseHoy: json['clase_hoy'] == null
            ? null
            : ClaseHoy.fromJson(json['clase_hoy'] as Map<String, dynamic>),
        entregas: (json['entregas'] as List<dynamic>? ?? const [])
            .map((e) => EntregaItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        cuestionarios: (json['cuestionarios'] as List<dynamic>? ?? const [])
            .map((e) => CuestionarioItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        avisosSinLeer: json['avisos_sin_leer'] as int? ?? 0,
        avisos: (json['avisos'] as List<dynamic>? ?? const [])
            .map((e) => AvisoItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
