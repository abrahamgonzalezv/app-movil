import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/storage/almacen_sesion.dart';
import 'auth_repositorio.dart';
import 'auth_repositorio_simulado.dart';

class SesionServicio {
  final AlmacenSesion _almacenSesion;
  // TODO: cambiar a AuthRepositorioApi cuando esté listo
  final AuthRepositorio _authRepositorio;

 SesionServicio({
    AlmacenSesion almacenSesion = const AlmacenSesion(),
    AuthRepositorio? authRepositorio,
  })  : _almacenSesion = almacenSesion,
        _authRepositorio = authRepositorio ?? AuthRepositorioSimulado();

  Future<void> cerrarSesion(BuildContext context) async {
    final token = await _almacenSesion.leerToken();
    if (token != null && token.isNotEmpty) {
      try {
        await _authRepositorio.logout(token);
      } catch (_) {
        // Si falla la llamada remota al cerrar sesión, igual limpiamos localmente
      }
    }
    await _almacenSesion.borrarToken();
    if (!context.mounted) return;
    context.go('/bienvenida');
  }

  Future<void> manejarErrorApi(BuildContext context, ErrorApi error) async {
    if (error.codigo == 'sesion_invalida') {
      await _almacenSesion.borrarToken();
      if (!context.mounted) return;
      context.go('/bienvenida');
    }
  }
}