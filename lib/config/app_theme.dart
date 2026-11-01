import 'package:flutter/material.dart';

class TemaAplicacion {
  static const Color colorPrimario = Color(0xFF0052CC);
  static const Color colorPrimarioClaro = Color(0xFF2684FF);
  static const Color colorFondo = Color(0xFFF4F5F7);
  static const Color colorTextoPrimario = Color(0xFF172B4D);
  static const Color colorSuperficie = Colors.white;

  static ThemeData get temaClaro {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorPrimario,
        primary: colorPrimario,
        secondary: colorPrimarioClaro,
        surface: colorSuperficie,
      ),
      scaffoldBackgroundColor: colorFondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: colorSuperficie,
        foregroundColor: colorTextoPrimario,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
