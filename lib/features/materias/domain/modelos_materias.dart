class Materia {
  const Materia({required this.id, required this.nombre});

  final int id;
  final String nombre;

  factory Materia.fromJson(Map<String, dynamic> json) => Materia(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
      );
}

class MaterialItem {
  const MaterialItem({
    required this.id,
    required this.titulo,
    required this.tema,
    required this.tipo,
    required this.url,
    required this.fecha,
  });

  final int id;
  final String titulo;
  final String tema;
  final String tipo; // pdf, imagen, word, powerpoint
  final String url;
  final DateTime fecha;

  bool get esNuevo => DateTime.now().difference(fecha).inDays <= 7;

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        tema: json['tema'] as String,
        tipo: json['tipo'] as String,
        url: json['url'] as String,
        fecha: DateTime.parse(json['fecha'] as String),
      );
}

class VideoItem {
  const VideoItem({
    required this.id,
    required this.titulo,
    required this.tema,
    required this.fuente,
    required this.youtubeId,
    required this.duracionSeg,
    required this.fecha,
  });

  final int id;
  final String titulo;
  final String tema;
  final String fuente; // youtube
  final String youtubeId;
  final int duracionSeg;
  final DateTime fecha;

  bool get esNuevo => DateTime.now().difference(fecha).inDays <= 7;

  factory VideoItem.fromJson(Map<String, dynamic> json) => VideoItem(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        tema: json['tema'] as String,
        fuente: json['fuente'] as String,
        youtubeId: json['youtube_id'] as String,
        duracionSeg: json['duracion_seg'] as int,
        fecha: DateTime.parse(json['fecha'] as String),
      );
}
