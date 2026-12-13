import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MantenimientoOActualizarAppScreen extends StatelessWidget {
  final String tipo;
  final String mensaje;

  const MantenimientoOActualizarAppScreen({
    super.key,
    this.tipo = 'mantenimiento',
    this.mensaje = 'Estamos realizando tareas de mantenimiento programado.',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esActualizacion = tipo == 'actualizar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          esActualizacion ? 'Actualizar aplicación' : 'Mantenimiento',
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  esActualizacion
                      ? Icons.system_update_rounded
                      : Icons.engineering_rounded,
                  size: 76,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  esActualizacion
                      ? 'Actualización requerida'
                      : 'Servicio en mantenimiento',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  mensaje,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            esActualizacion
                                ? 'Abriendo la tienda de aplicaciones...'
                                : 'Botón "Ir a la tienda" presionado.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.storefront_rounded),
                    label: const Text('Ir a la tienda'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go('/arranque'),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
