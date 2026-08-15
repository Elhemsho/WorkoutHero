import 'package:flutter/material.dart';

class AppTheme {
  static const _bg = Color(0xFF0D0D12);
  static const _surface = Color(0xFF17171F);
  static const _accent = Color(0xFF8E2DE2);

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      colorScheme: const ColorScheme.dark(
        surface: _surface,
        primary: _accent,
        secondary: Colors.cyanAccent,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Colors.white70),
        titleLarge: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _surface,
        elevation: 0,
      ),
    );
  }
}