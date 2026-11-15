import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'config/app_theme.dart';
import 'views/inicio_view.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/dashboard_view.dart';
import 'views/create_bill_view.dart';
import 'views/qr_carousel_view.dart';
import 'views/pay_bill_view.dart';
import 'views/history_view.dart';
import 'views/verify_email_view.dart';
import 'views/scan_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AplicacionSplitPay());
}

class AplicacionSplitPay extends StatelessWidget {
  const AplicacionSplitPay({super.key});

  @override
  Widget build(BuildContext contexto) {
    return MaterialApp(
      title: 'SplitPay',
      debugShowCheckedModeBanner: false,
      theme: TemaAplicacion.temaClaro,
      initialRoute: '/inicio',
      routes: {
        '/inicio': (contexto) => const VistaInicio(),
        '/login': (contexto) => const VistaInicioSesion(),
        '/register': (contexto) => const VistaRegistro(),
        '/dashboard': (contexto) => const VistaPanel(),
        '/create-bill': (contexto) => const VistaCrearCuenta(),
        '/qr-carousel': (contexto) => const VistaCarruselQr(),
        '/pay-bill': (contexto) => const VistaPagarCuenta(),
        '/history': (contexto) => const VistaHistorial(),
        '/verificar-correo': (contexto) => const VistaVerificarCorreo(),
        '/scan': (contexto) => const VistaEscanear(),
      },
    );
  }
}
