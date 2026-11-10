import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TemaAplicacion {
  // Colores de marca (paleta del PPT)
  static const Color colorPrimario = Color(0xFF2563EB);      // Azul eléctrico: botones y acciones
  static const Color colorPrimarioClaro = Color(0xFF06B6D4); // Cian: acentos
  static const Color colorFondo = Color(0xFFF3F6FA);         // Gris claro: fondo de pantallas
  static const Color colorTextoPrimario = Color(0xFF101B35); // Azul marino: texto principal
  static const Color colorMarino = colorTextoPrimario;       // Azul marino: fondos oscuros (Inicio, tarjeta de saldo)
  static const Color colorSuperficie = Colors.white;         // Tarjetas y campos

  // Colores de apoyo
  static const Color colorTextoSecundario = Color(0xFF5B6B85); // Descripciones
  static const Color colorBorde = Color(0xFFE2E8F0);           // Bordes y divisores
  static const Color colorAzulSuave = Color(0xFFE3ECFD);       // Fondos de íconos y avatares

  // Estados de pago
  static const Color colorPagado = Color(0xFF047857);          // Texto del chip "Pagado"
  static const Color colorPagadoFondo = Color(0xFFD1FAE5);     // Fondo del chip "Pagado"
  static const Color colorPendiente = Color(0xFFB45309);       // Texto del chip "Pendiente"
  static const Color colorPendienteFondo = Color(0xFFFEF3C7);  // Fondo del chip "Pendiente"

  // Forma común de botones y campos (esquinas de 12 px, como en Figma)
  static final BorderRadius bordeRedondeado = BorderRadius.circular(12);

  static ThemeData get temaClaro {
    return ThemeData(
      useMaterial3: true,
      // Tipografía Inter, la misma de la guía de estilo
      textTheme: GoogleFonts.interTextTheme(),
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

      // Botón principal (azul)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorPrimario,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: bordeRedondeado),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      // Botón secundario (blanco con borde)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorTextoPrimario,
          backgroundColor: colorSuperficie,
          minimumSize: const Size(64, 52),
          side: const BorderSide(color: colorBorde, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: bordeRedondeado),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Enlaces ("¿Olvidaste tu contraseña?", "Ver todas")
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorPrimario,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),

      // Campos de texto
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorSuperficie,
        hintStyle: const TextStyle(color: colorTextoSecundario),
        prefixIconColor: colorTextoSecundario,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: const BorderSide(color: colorBorde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: const BorderSide(color: colorBorde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: const BorderSide(color: colorPrimario, width: 1.5),
        ),
      ),
    );
  }
}
