import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF09090B); // Ультра-черный OLED
  static const Color surface = Color(0xFF18181B);    // Серый графит
  static const Color accentNeon = Color(0xFFD946EF); // Розовый неон
  static const Color borderNeon = Color(0xFF8B5CF6); // Фиолетовый неон

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      cardColor: surface,
      colorScheme: const ColorScheme.dark(
        primary: accentNeon,
        surface: surface,
      ),
    );
  }
}