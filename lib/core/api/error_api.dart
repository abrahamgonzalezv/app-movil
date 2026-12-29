import '../config/entorno.dart';

class ErrorApi implements Exception {
  final String codigo;
  final String mensaje;
  final int? reintentarEnSegundos;
  final int? codigoEstado;

  ErrorApi({
    required this.codigo,
    required this.mensaje,
    this.reintentarEnSegundos,
    this.codigoEstado,
  });

  /// Formato exacto del contrato de error (p. ej. 429 en bloqueo de cuenta).
  Map<String, dynamic> toJson() => {
        'error': {
          'codigo': codigo,
          'mensaje': mensaje,
          if (reintentarEnSegundos != null) 'reintentar_en': reintentarEnSegundos,
        },
      };

  factory ErrorApi.fromJson(
    Map<String, dynamic> json, {
    int? codigoEstado,
  }) {
    final errorData = json['error'] is Map<String, dynamic>
        ? json['error'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawReintentar = errorData['reintentar_en'];
    final segundos = rawReintentar is num ? rawReintentar.toInt() : null;

    return ErrorApi(
      codigo: errorData['codigo']?.toString() ?? 'error_desconocido',
      mensaje:
          errorData['mensaje']?.toString() ?? 'Ocurrió un error inesperado.',
      reintentarEnSegundos: segundos,
      codigoEstado: codigoEstado,
    );
  }

  factory ErrorApi.respuesta401SesionInvalida({
    String mensaje = 'Sesión inválida o expirada.',
  }) {
    return ErrorApi.fromJson(
      {
        'error': {
          'codigo': 'sesion_invalida',
          'mensaje': mensaje,
        },
      },
      codigoEstado: 401,
    );
  }

  factory ErrorApi.respuesta429CuentaBloqueada({
    required int reintentarEnSegundos,
    String mensaje = 'Demasiados intentos. Intenta de nuevo más tarde.',
  }) {
    return ErrorApi.fromJson(
      {
        'error': {
          'codigo': 'cuenta_bloqueada',
          'mensaje': mensaje,
          'reintentar_en': reintentarEnSegundos,
        },
      },
      codigoEstado: 429,
    );
  }

  bool get esCuentaBloqueada => codigo == 'cuenta_bloqueada';

  bool get esSesionInvalida => codigo == 'sesion_invalida' || codigoEstado == 401;

  String? textoReintentoMinutos([int? segundosOverride]) {
    final segundos = segundosOverride ?? reintentarEnSegundos;
    if (segundos == null || segundos <= 0) return null;
    final minutos = (segundos / 60).ceil();
    return 'Intenta de nuevo en $minutos min';
  }

  @override
  String toString() => mensaje;
}

class ErrorSinRed implements Exception {
  final String mensaje;

  const ErrorSinRed([
    this.mensaje = Entorno.mensajeSinRedSimulado,
  ]);

  @override
  String toString() => mensaje;
}
