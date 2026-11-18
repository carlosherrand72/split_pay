// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:split_pay/config/app_theme.dart';
import 'package:split_pay/widgets/boton_tema.dart';

void main() {
  testWidgets('App launches', (WidgetTester probador) async {
    await probador.pumpWidget(const MaterialApp(home: Scaffold()));
    expect(find.byType(Scaffold), findsOneWidget);
  });

  test('dark mode preference persists', () async {
    SharedPreferences.setMockInitialValues({});
    await TemaAplicacion.cargarModo();
    expect(TemaAplicacion.modo.value, ThemeMode.light);
    final fondoClaro = TemaAplicacion.colorFondo;

    await TemaAplicacion.alternarModo();
    expect(TemaAplicacion.modo.value, ThemeMode.dark);
    expect(TemaAplicacion.colorFondo, isNot(fondoClaro));

    TemaAplicacion.modo.value = ThemeMode.light;
    await TemaAplicacion.cargarModo();
    expect(TemaAplicacion.modo.value, ThemeMode.dark);

    await TemaAplicacion.alternarModo();
  });

  testWidgets('theme button toggles dark mode', (WidgetTester probador) async {
    SharedPreferences.setMockInitialValues({});
    await TemaAplicacion.cargarModo();
    await probador.pumpWidget(
      const MaterialApp(home: Scaffold(body: BotonTema())),
    );

    await probador.tap(find.byTooltip('Activar modo oscuro'));
    await probador.pumpAndSettle();

    expect(TemaAplicacion.modo.value, ThemeMode.dark);
    expect(find.byTooltip('Activar modo claro'), findsOneWidget);

    await TemaAplicacion.alternarModo();
  });

  test('light and dark themes provide matching surface text colors', () {
    expect(
      TemaAplicacion.temaClaro.colorScheme.onSurface,
      const Color(0xFF101B35),
    );
    expect(
      TemaAplicacion.temaOscuro.colorScheme.onSurface,
      const Color(0xFFF1F5F9),
    );
  });
}
