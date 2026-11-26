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
import 'views/movements_view.dart';
import 'views/profile_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await TemaAplicacion.cargarModo();
  runApp(const AplicacionSplitPay());
}

class AplicacionSplitPay extends StatelessWidget {
  const AplicacionSplitPay({super.key});

  @override
  Widget build(BuildContext contexto) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: TemaAplicacion.modo,
      builder: (contexto, modo, _) => MaterialApp(
        title: 'SplitPay',
        debugShowCheckedModeBanner: false,
        theme: TemaAplicacion.temaClaro,
        darkTheme: TemaAplicacion.temaOscuro,
        themeMode: modo,
        initialRoute: '/inicio',
        routes: {
          '/inicio': (contexto) => _pagina(() => const VistaInicio()),
          '/login': (contexto) => _pagina(() => const VistaInicioSesion()),
          '/register': (contexto) => _pagina(() => const VistaRegistro()),
          '/dashboard': (contexto) => _pagina(() => const VistaPanel()),
          '/create-bill': (contexto) => _pagina(() => const VistaCrearCuenta()),
          '/qr-carousel': (contexto) => _pagina(() => const VistaCarruselQr()),
          '/pay-bill': (contexto) => _pagina(() => const VistaPagarCuenta()),
          '/history': (contexto) => _pagina(() => const VistaHistorial()),
          '/verificar-correo': (contexto) =>
              _pagina(() => const VistaVerificarCorreo()),
          '/scan': (contexto) => _pagina(() => const VistaEscanear()),
          '/movements': (contexto) => _pagina(() => const VistaMovimientos()),
          '/profile': (contexto) => _pagina(() => const VistaPerfil()),
        },
      ),
    );
  }

  Widget _pagina(Widget Function() construir) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: TemaAplicacion.modo,
      builder: (contexto, modo, _) => construir(),
    );
  }
}
