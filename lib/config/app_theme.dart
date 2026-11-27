import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemaAplicacion {
  static final ValueNotifier<ThemeMode> modo = ValueNotifier(ThemeMode.light);
  static const String _claveModoOscuro = 'modo_oscuro';

  // Colores de marca (paleta del PPT)
  static const Color colorPrimario = Color(
    0xFF2563EB,
  ); // Azul eléctrico: botones y acciones
  static const Color colorPrimarioClaro = Color(0xFF06B6D4); // Cian: acentos
  static const Color colorMarino = Color(
    0xFF101B35,
  ); // Azul marino: fondos oscuros (Inicio, tarjeta de saldo)

  static bool get _esOscuro => modo.value == ThemeMode.dark;

  static Color get colorFondo =>
      _esOscuro ? const Color(0xFF111827) : const Color(0xFFF3F6FA);
  static Color get colorTextoPrimario =>
      _esOscuro ? const Color(0xFFF1F5F9) : const Color(0xFF101B35);
  static Color get colorSuperficie =>
      _esOscuro ? const Color(0xFF1F2937) : Colors.white;

  // Colores de apoyo
  static Color get colorTextoSecundario =>
      _esOscuro ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
  static Color get colorPendienteTexto =>
      _esOscuro ? const Color(0xFFFCD34D) : colorPendiente;
  static Color get colorBorde =>
      _esOscuro ? const Color(0xFF374151) : const Color(0xFFE2E8F0);
  static Color get colorAzulSuave =>
      _esOscuro ? const Color(0xFF263B59) : const Color(0xFFE3ECFD);

  // Estados de pago
  static const Color colorPagado = Color(0xFF065F46);
  static Color get colorPagadoFondo =>
      _esOscuro ? const Color(0xFFA7F3D0) : const Color(0xFFD1FAE5);
  static const Color colorPendiente = Color(0xFF92400E);
  static Color get colorPendienteFondo =>
      _esOscuro ? const Color(0xFFFDE68A) : const Color(0xFFFEF3C7);
  // Pago parcial (abonos): azul
  static const Color colorParcial = Color(0xFF1E40AF);
  static Color get colorParcialFondo =>
      _esOscuro ? const Color(0xFFBFDBFE) : const Color(0xFFDBEAFE);

  // Forma común de botones y campos (esquinas de 12 px, como en Figma)
  static final BorderRadius bordeRedondeado = BorderRadius.circular(12);

  static Future<void> cargarModo() async {
    final preferencias = await SharedPreferences.getInstance();
    modo.value = preferencias.getBool(_claveModoOscuro) == true
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  static Future<void> alternarModo() async {
    final siguiente = _esOscuro ? ThemeMode.light : ThemeMode.dark;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(_claveModoOscuro, siguiente == ThemeMode.dark);
    modo.value = siguiente;
  }

  static ThemeData get temaClaro => _crearTema(Brightness.light);
  static ThemeData get temaOscuro => _crearTema(Brightness.dark);

  static ThemeData _crearTema(Brightness brillo) {
    final esOscuro = brillo == Brightness.dark;
    final colorFondoTema = esOscuro
        ? const Color(0xFF111827)
        : const Color(0xFFF3F6FA);
    final colorTextoPrimarioTema = esOscuro
        ? const Color(0xFFF1F5F9)
        : const Color(0xFF101B35);
    final colorSuperficieTema = esOscuro
        ? const Color(0xFF1F2937)
        : Colors.white;
    final colorTextoSecundarioTema = esOscuro
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF475569);
    final colorBordeTema = esOscuro
        ? const Color(0xFF374151)
        : const Color(0xFFE2E8F0);
    final esquema = ColorScheme.fromSeed(
      seedColor: colorPrimario,
      brightness: brillo,
      primary: colorPrimario,
      secondary: colorPrimarioClaro,
      surface: colorSuperficieTema,
      onSurface: colorTextoPrimarioTema,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brillo,
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: colorTextoPrimarioTema,
        displayColor: colorTextoPrimarioTema,
      ),
      colorScheme: esquema,
      scaffoldBackgroundColor: colorFondoTema,
      appBarTheme: AppBarTheme(
        backgroundColor: colorSuperficieTema,
        foregroundColor: colorTextoPrimarioTema,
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
          foregroundColor: colorTextoPrimarioTema,
          backgroundColor: colorSuperficieTema,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: colorBordeTema, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: bordeRedondeado),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Enlaces ("¿Olvidaste tu contraseña?", "Ver todas")
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brillo == Brightness.dark
              ? const Color(0xFF93C5FD)
              : colorPrimario,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),

      // Campos de texto
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorSuperficie,
        hintStyle: TextStyle(color: colorTextoSecundarioTema),
        // Texto de ayuda y etiqueta con el mismo gris legible del resto
        helperStyle: TextStyle(color: colorTextoSecundarioTema, fontSize: 12),
        labelStyle: TextStyle(color: colorTextoSecundarioTema),
        prefixIconColor: colorTextoSecundarioTema,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: BorderSide(color: colorBordeTema),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: BorderSide(color: colorBordeTema),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: bordeRedondeado,
          borderSide: const BorderSide(color: colorPrimario, width: 1.5),
        ),
      ),
    );
  }
}
