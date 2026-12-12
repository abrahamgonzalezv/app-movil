import 'package:flutter/material.dart';

import '../../auth/data/sesion_servicio.dart';

class InicioConMenuInferiorScreen extends StatelessWidget {
  const InicioConMenuInferiorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Inicio con menú inferior',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => SesionServicio().cerrarSesion(context),
              child: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}