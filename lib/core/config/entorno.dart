class Entorno {
  Entorno._();

  /// Cambia a `false` cuando la API real esté lista.
  static const bool usarApiSimulada = true;

  static const String baseUrl = 'https://api.ejemplo.edu/api/app/v1';

  // Constantes de simulación para pruebas de arranque 
  static const bool simularMantenimiento = false;
  static const String mensajeMantenimientoSimulado =
      'Estamos realizando tareas de mantenimiento programado.';

  static const String versionActualApp = '1.0.0';
  static const String versionMinimaSimulada = '1.0.0';
  static const String mensajeActualizarSimulado =
      'Hay una nueva versión disponible. Actualiza la app para continuar.';

  // Simulación de falta de conexión 
  static const bool simularSinRed = false;
  static const String mensajeSinRedSimulado =
      'No pudimos conectar. Revisa tu internet e inténtalo de nuevo.';
}
