class Config {
  final String versionMinimaAndroid;
  final String versionMinimaIos;
  final bool mantenimientoActivo;
  final String mensajeMantenimiento;

  Config({
    required this.versionMinimaAndroid,
    required this.versionMinimaIos,
    required this.mantenimientoActivo,
    required this.mensajeMantenimiento,
  });

  factory Config.fromJson(Map<String, dynamic> json) {
    final versionMin = json['version_minima'] ?? {};
    final mant = json['mantenimiento'] ?? {};
    return Config(
      versionMinimaAndroid: versionMin['android'] ?? '1.0.0',
      versionMinimaIos: versionMin['ios'] ?? '1.0.0',
      mantenimientoActivo: mant['activo'] ?? false,
      mensajeMantenimiento: mant['mensaje'] ?? '',
    );
  }
}
