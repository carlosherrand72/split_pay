import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/logo_splitpay.dart';

/// Pantalla de inicio de sesión (mockup "02 · Login").
/// Es StatefulWidget porque los TextEditingController deben crearse una sola vez
/// y liberarse en dispose(); si se crean dentro de build() se pierden en cada redibujado.
class VistaInicioSesion extends StatefulWidget {
  const VistaInicioSesion({super.key});

  @override
  State<VistaInicioSesion> createState() => _EstadoVistaInicioSesion();
}

class _EstadoVistaInicioSesion extends State<VistaInicioSesion> {
  final ControladorAutenticacion _controladorAutenticacion = ControladorAutenticacion();
  final TextEditingController _controladorCorreo = TextEditingController();
  final TextEditingController _controladorContrasena = TextEditingController();

  @override
  void dispose() {
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              // En tablets o en la web el formulario no pasa de 420 px de ancho
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: LogoSplitPay(tamano: 56)),
                  const SizedBox(height: 14),
                  const Text(
                    'Bienvenido a SplitPay',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: TemaAplicacion.colorTextoPrimario,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Inicia sesión para dividir tus cuentas',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: TemaAplicacion.colorTextoSecundario),
                  ),
                  const SizedBox(height: 32),

                  const _Etiqueta('Correo electrónico'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _controladorCorreo,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'correo@ejemplo.com',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const _Etiqueta('Contraseña'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _controladorContrasena,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('¿Olvidaste tu contraseña?'),
                    ),
                  ),
                  const SizedBox(height: 8),

                  ElevatedButton(
                    onPressed: () => _controladorAutenticacion.iniciarSesionConCorreo(
                      contexto,
                      _controladorCorreo.text,
                      _controladorContrasena.text,
                    ),
                    child: const Text('Iniciar sesión'),
                  ),
                  const SizedBox(height: 24),

                  const Row(
                    children: [
                      Expanded(child: Divider(color: TemaAplicacion.colorBorde)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('o', style: TextStyle(color: TemaAplicacion.colorTextoSecundario)),
                      ),
                      Expanded(child: Divider(color: TemaAplicacion.colorBorde)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  OutlinedButton(
                    onPressed: () => _controladorAutenticacion.iniciarSesionConGoogle(contexto),
                    child: const Text('Continuar con Google'),
                  ),
                  const SizedBox(height: 32),

                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        '¿No tienes cuenta?',
                        style: TextStyle(fontSize: 14, color: TemaAplicacion.colorTextoSecundario),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Regístrate', style: TextStyle(fontSize: 14)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto pequeño que va encima de cada campo.
class _Etiqueta extends StatelessWidget {
  final String texto;

  const _Etiqueta(this.texto);

  @override
  Widget build(BuildContext contexto) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: TemaAplicacion.colorTextoSecundario,
      ),
    );
  }
}
