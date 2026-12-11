import 'curso.dart';

class Usuario {
  final int id;
  final String nombre;
  final String correo;
  final String? foto;

  Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    this.foto,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['nombre'],
      correo: json['correo'],
      foto: json['foto'],
    );
  }
}

class SesionMe {
  final Usuario usuario;
  final List<String> perfiles;
  final List<Curso> cursos;

  SesionMe({
    required this.usuario,
    required this.perfiles,
    required this.cursos,
  });
}

class ResultadoLogin {
  final String token;
  final Usuario usuario;

  ResultadoLogin({
    required this.token,
    required this.usuario,
  });
}