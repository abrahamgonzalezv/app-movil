import 'package:flutter/material.dart';

class InscripcionNoActivaScreen extends StatelessWidget {
  const InscripcionNoActivaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Inscripción no activa',
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}
