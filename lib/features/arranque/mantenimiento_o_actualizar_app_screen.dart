import 'package:flutter/material.dart';

class MantenimientoOActualizarAppScreen extends StatelessWidget {
  const MantenimientoOActualizarAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Mantenimiento o actualizar app',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}