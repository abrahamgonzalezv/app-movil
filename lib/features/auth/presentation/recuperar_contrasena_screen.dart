import 'package:flutter/material.dart';

class RecuperarContrasenaScreen extends StatelessWidget {
  const RecuperarContrasenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Recuperar contraseña',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}