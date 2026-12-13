import '../domain/config.dart';

abstract class ConfigRepositorio {
  Future<Config> obtenerConfiguracion();
}
