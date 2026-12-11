import 'package:flutter/material.dart';

class ElegirPerfilYCursoScreen extends StatelessWidget {
  const ElegirPerfilYCursoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Elegir perfil y curso',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}