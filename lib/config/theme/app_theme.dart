import 'package:flutter/material.dart';

class AppTheme {
  ThemeData getTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF073854),
        primary: const Color(0xFF073854),
        secondary: const Color(0xFFBF9A4A),
      ),
    );
  }
}