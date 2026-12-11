class Curso {
  final int id;
  final String nombre;
  final String estado; // 'activa' o 'inactiva'

  Curso({
    required this.id,
    required this.nombre,
    required this.estado,
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json['id'],
      nombre: json['nombre'],
      estado: json['estado'],
    );
  }
}