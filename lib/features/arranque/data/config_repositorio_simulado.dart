import '../../../core/config/entorno.dart';
import '../domain/config.dart';
import 'config_repositorio.dart';

class ConfigRepositorioSimulado implements ConfigRepositorio {
  @override
  Future<Config> obtenerConfiguracion() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Config(
      versionMinimaAndroid: Entorno.versionMinimaSimulada,
      versionMinimaIos: Entorno.versionMinimaSimulada,
      mantenimientoActivo: Entorno.simularMantenimiento,
      mensajeMantenimiento: Entorno.mensajeMantenimientoSimulado,
    );
  }
}
