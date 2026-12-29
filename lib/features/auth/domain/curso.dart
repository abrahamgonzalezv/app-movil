class Curso {
  final int id;
  final String nombre;
  final String estado; // 'activa' o 'inactiva'

  const Curso({
    required this.id,
    required this.nombre,
    required this.estado,
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      estado: json['estado'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Curso && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
