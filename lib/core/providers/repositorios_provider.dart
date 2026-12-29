import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/arranque/data/config_repositorio.dart';
import '../../features/arranque/data/config_repositorio_api.dart';
import '../../features/arranque/data/config_repositorio_simulado.dart';
import '../../features/auth/data/auth_repositorio.dart';
import '../../features/auth/data/auth_repositorio_api.dart';
import '../../features/auth/data/auth_repositorio_simulado.dart';
import '../../features/inicio/data/inicio_repositorio.dart';
import '../../features/inicio/data/inicio_repositorio_api.dart';
import '../../features/inicio/data/inicio_repositorio_simulado.dart';
import '../../features/materias/data/materias_repositorio.dart';
import '../../features/materias/data/materias_repositorio_api.dart';
import '../../features/materias/data/materias_repositorio_simulado.dart';
import '../api/api_client.dart';
import '../config/entorno.dart';

final clienteApiProvider = Provider<ClienteApi>((ref) {
  // TODO: Configurar baseUrl / interceptores de ClienteApi según entorno.dart
  return ClienteApi();
});

final configRepositorioProvider = Provider<ConfigRepositorio>((ref) {
  if (Entorno.usarApiSimulada) {
    return ConfigRepositorioSimulado();
  }
  return ConfigRepositorioApi(ref.read(clienteApiProvider));
});

final authRepositorioProvider = Provider<AuthRepositorio>((ref) {
  if (Entorno.usarApiSimulada) {
    return AuthRepositorioSimulado();
  }
  return AuthRepositorioApi(ref.read(clienteApiProvider));
});

final inicioRepositorioProvider = Provider<InicioRepositorio>((ref) {
  if (Entorno.usarApiSimulada) {
    return InicioRepositorioSimulado();
  }
  return InicioRepositorioApi(ref.read(clienteApiProvider));
});

final materiasRepositorioProvider = Provider<MateriasRepositorio>((ref) {
  if (Entorno.usarApiSimulada) {
    return MateriasRepositorioSimulado();
  }
  return MateriasRepositorioApi(ref.read(clienteApiProvider));
});
