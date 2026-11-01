import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'views/login_view.dart';
import 'views/dashboard_view.dart';
import 'views/create_bill_view.dart';
import 'views/qr_carousel_view.dart';
import 'views/pay_bill_view.dart';

void main() {
  runApp(const AplicacionSplitFair());
}

class AplicacionSplitFair extends StatelessWidget {
  const AplicacionSplitFair({super.key});

  @override
  Widget build(BuildContext contexto) {
    return MaterialApp(
      title: 'SplitFair RD',
      debugShowCheckedModeBanner: false,
      theme: TemaAplicacion.temaClaro,
      initialRoute: '/login',
      routes: {
        '/login': (contexto) => const VistaInicioSesion(),
        '/dashboard': (contexto) => const VistaPanel(),
        '/create-bill': (contexto) => const VistaCrearCuenta(),
        '/qr-carousel': (contexto) => const VistaCarruselQr(),
        '/pay-bill': (contexto) => const VistaPagarCuenta(),
      },
    );
  }
}
