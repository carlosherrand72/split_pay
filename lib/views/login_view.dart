import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';

class VistaInicioSesion extends StatefulWidget {
  const VistaInicioSesion({super.key});

  @override
  State<VistaInicioSesion> createState() => _EstadoVistaInicioSesion();
}

class _EstadoVistaInicioSesion extends State<VistaInicioSesion> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorCorreo = TextEditingController();
  final _controladorContrasena = TextEditingController();
  final _controladorAuth = ControladorAutenticacion();
  bool _cargando = false;

  @override
  void dispose() {
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    super.dispose();
  }

  void _iniciarSesion() async {
    if (_claveFormulario.currentState!.validate()) {
      setState(() => _cargando = true);

      await _controladorAuth.iniciarSesionConCorreo(
        context,
        _controladorCorreo.text.trim(),
        _controladorContrasena.text,
      );

      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      backgroundColor: TemaAplicacion.colorFondo,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _claveFormulario,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: TemaAplicacion.colorPrimario,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Título
                    const Text(
                      'Bienvenido a SplitPay',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Inicia sesión para dividir tus cuentas',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: TemaAplicacion.colorTextoSecundario,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Label correo
                    const Text(
                      'Correo electrónico',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _controladorCorreo,
                      keyboardType: TextInputType.emailAddress,
                      validator: _controladorAuth.validarCorreo,
                      decoration: InputDecoration(
                        hintText: 'correo@ejemplo.com',
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: const BorderSide(color: TemaAplicacion.colorBorde),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: const BorderSide(color: TemaAplicacion.colorBorde),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Label contraseña
                    const Text(
                      'Contraseña',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _controladorContrasena,
                      obscureText: true,
                      validator: _controladorAuth.validarContrasena,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: const BorderSide(color: TemaAplicacion.colorBorde),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: const BorderSide(color: TemaAplicacion.colorBorde),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ¿Olvidaste tu contraseña?
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: contexto,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Recuperar contraseña'),
                              content: const Text('Próximamente disponible.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(
                            fontSize: 13,
                            color: TemaAplicacion.colorPrimario,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Botón Iniciar Sesión
                    ElevatedButton(
                      onPressed: _cargando ? null : _iniciarSesion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TemaAplicacion.colorPrimario,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                        ),
                      ),
                      child: _cargando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Iniciar sesión',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Separador "o"
                    const Row(
                      children: [
                        Expanded(child: Divider(color: TemaAplicacion.colorBorde)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'o',
                            style: TextStyle(color: TemaAplicacion.colorTextoSecundario, fontSize: 13),
                          ),
                        ),
                        Expanded(child: Divider(color: TemaAplicacion.colorBorde)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Botón Google
                    OutlinedButton(
                      onPressed: () =>
                          _controladorAuth.iniciarSesionConGoogle(contexto),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                        ),
                        side: const BorderSide(color: TemaAplicacion.colorBorde, width: 1.5),
                        backgroundColor: Colors.white,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.network(
                            'https://www.google.com/favicon.ico',
                            width: 20,
                            height: 20,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.g_mobiledata, size: 24, color: Colors.red),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Continuar con Google',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: TemaAplicacion.colorTextoPrimario,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Link para registro
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '¿No tienes cuenta? ',
                          style: TextStyle(
                            color: TemaAplicacion.colorTextoSecundario,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushNamed(contexto, '/register'),
                          child: const Text(
                            'Regístrate',
                            style: TextStyle(
                              color: TemaAplicacion.colorPrimario,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
