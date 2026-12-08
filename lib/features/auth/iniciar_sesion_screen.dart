import 'package:flutter/material.dart';

class IniciarSesionScreen extends StatelessWidget {
  const IniciarSesionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text('Iniciar sesión', style: theme.textTheme.headlineMedium),
      ),
    );
  }
}