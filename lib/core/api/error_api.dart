class ErrorApi implements Exception {
  final String codigo;
  final String mensaje;

  ErrorApi({required this.codigo, required this.mensaje});

  factory ErrorApi.fromJson(Map<String, dynamic> json) {
    final errorData = json['error'] ?? {};
    return ErrorApi(
      codigo: errorData['codigo'] ?? 'error_desconocido',
      mensaje: errorData['mensaje'] ?? 'Ocurrió un error inesperado.',
    );
  }

  @override
  String toString() => mensaje;
}
