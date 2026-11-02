import 'package:flutter/material.dart';

class TemaAplicacion {
  // Colores de marca (paleta del PPT)
  static const Color colorPrimario = Color(0xFF2563EB);      // Azul eléctrico: botones y acciones
  static const Color colorPrimarioClaro = Color(0xFF06B6D4); // Cian: acentos
  static const Color colorFondo = Color(0xFFF3F6FA);         // Gris claro: fondo de pantallas
  static const Color colorTextoPrimario = Color(0xFF101B35); // Azul marino: texto principal
  static const Color colorSuperficie = Colors.white;         // Tarjetas y campos

  // Colores de apoyo
  static const Color colorTextoSecundario = Color(0xFF5B6B85); // Descripciones
  static const Color colorBorde = Color(0xFFE2E8F0);           // Bordes y divisores

  // Estados de pago
  static const Color colorPagado = Color(0xFF047857);          // Texto del chip "Pagado"
  static const Color colorPagadoFondo = Color(0xFFD1FAE5);     // Fondo del chip "Pagado"
  static const Color colorPendiente = Color(0xFFB45309);       // Texto del chip "Pendiente"
  static const Color colorPendienteFondo = Color(0xFFFEF3C7);  // Fondo del chip "Pendiente"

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
