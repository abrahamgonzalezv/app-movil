import '../../../core/api/api_client.dart';
import '../domain/config.dart';
import 'config_repositorio.dart';

class ConfigRepositorioApi implements ConfigRepositorio {
  final ClienteApi clienteApi;

  ConfigRepositorioApi(this.clienteApi);

  @override
  Future<Config> obtenerConfiguracion() async {
    // TODO: Implementar llamada real GET /config con Dio
    throw UnimplementedError('API real pendiente');
  }
}
