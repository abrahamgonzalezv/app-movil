import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/providers/repositorios_provider.dart';
import '../../../core/storage/almacen_sesion.dart';

class SesionServicio {
  final AlmacenSesion _almacenSesion;

  const SesionServicio({AlmacenSesion? almacenSesion})
      : _almacenSesion = almacenSesion ?? const AlmacenSesion();

  Future<void> cerrarSesion(BuildContext context, WidgetRef ref) async {
    final authRepositorio = ref.read(authRepositorioProvider);
    final token = await _almacenSesion.leerToken();
    if (token != null && token.isNotEmpty) {
      try {
        await authRepositorio.logout(token);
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