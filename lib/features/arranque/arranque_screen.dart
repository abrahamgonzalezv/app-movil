import 'package:flutter/material.dart';

class ArranqueScreen extends StatelessWidget {
  const ArranqueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text('Arranque', style: theme.textTheme.headlineMedium),
      ),
    );
  }
}