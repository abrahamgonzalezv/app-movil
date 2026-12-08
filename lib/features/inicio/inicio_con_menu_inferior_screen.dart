import 'package:flutter/material.dart';

class InicioConMenuInferiorScreen extends StatelessWidget {
  const InicioConMenuInferiorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Inicio con menú inferior',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}