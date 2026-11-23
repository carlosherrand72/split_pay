import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/logo_splitpay.dart';

const _colorFondoInicioSesion = Color(0xFFF3F6FA);
const _colorSuperficieInicioSesion = Colors.white;
const _colorTextoInicioSesion = Color(0xFF101B35);
const _colorTextoSecundarioInicioSesion = Color(0xFF5B6B85);
const _colorBordeInicioSesion = Color(0xFFE2E8F0);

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
  bool _cargandoGoogle = false;
  bool _mostrarContrasena = false;

  @override
  void dispose() {
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    super.dispose();
  }

  void _iniciarSesion() async {
    if (!_cargandoGoogle && _claveFormulario.currentState!.validate()) {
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

  Future<void> _iniciarSesionConGoogle() async {
    setState(() => _cargandoGoogle = true);
    try {
      await _controladorAuth.iniciarSesionConGoogle(context);
    } finally {
      if (mounted) {
        setState(() => _cargandoGoogle = false);
      }
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      backgroundColor: _colorFondoInicioSesion,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _claveFormulario,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    const Center(child: LogoSplitPay(tamano: 64)),
                    const SizedBox(height: 24),

                    // Título
                    Text(
                      'Bienvenido a SplitPay',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _colorTextoInicioSesion,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Inicia sesión para dividir tus cuentas',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: _colorTextoSecundarioInicioSesion,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Label correo
                    Text(
                      'Correo electrónico',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _colorTextoInicioSesion,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _controladorCorreo,
                      keyboardType: TextInputType.emailAddress,
                      validator: _controladorAuth.validarCorreo,
                      style: const TextStyle(color: _colorTextoInicioSesion),
                      decoration: InputDecoration(
                        hintText: 'correo@ejemplo.com',
                        hintStyle: const TextStyle(
                          color: _colorTextoSecundarioInicioSesion,
                        ),
                        prefixIconColor: _colorTextoSecundarioInicioSesion,
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: BorderSide(
                            color: _colorBordeInicioSesion,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: BorderSide(
                            color: _colorBordeInicioSesion,
                          ),
                        ),
                        filled: true,
                        fillColor: _colorSuperficieInicioSesion,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Label contraseña
                    Text(
                      'Contraseña',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _colorTextoInicioSesion,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _controladorContrasena,
                      obscureText: !_mostrarContrasena,
                      validator: _controladorAuth.validarContrasena,
                      style: const TextStyle(color: _colorTextoInicioSesion),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        hintStyle: const TextStyle(
                          color: _colorTextoSecundarioInicioSesion,
                        ),
                        prefixIconColor: _colorTextoSecundarioInicioSesion,
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        suffixIcon: IconButton(
                          tooltip: _mostrarContrasena
                              ? 'Ocultar contraseña'
                              : 'Mostrar contraseña',
                          icon: Icon(
                            _mostrarContrasena
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: _colorTextoSecundarioInicioSesion,
                          ),
                          onPressed: () => setState(
                            () => _mostrarContrasena = !_mostrarContrasena,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: BorderSide(
                            color: _colorBordeInicioSesion,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          borderSide: BorderSide(
                            color: _colorBordeInicioSesion,
                          ),
                        ),
                        filled: true,
                        fillColor: _colorSuperficieInicioSesion,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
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
                        child: Text(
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
                      onPressed: _cargando || _cargandoGoogle
                          ? null
                          : _iniciarSesion,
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
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Separador "o"
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: _colorBordeInicioSesion),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'o',
                            style: TextStyle(
                              color: _colorTextoSecundarioInicioSesion,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: _colorBordeInicioSesion),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Botón Google
                    OutlinedButton(
                      onPressed: _cargando || _cargandoGoogle
                          ? null
                          : _iniciarSesionConGoogle,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: TemaAplicacion.bordeRedondeado,
                        ),
                        foregroundColor: _colorTextoInicioSesion,
                        side: BorderSide(
                          color: _colorBordeInicioSesion,
                          width: 1.5,
                        ),
                        backgroundColor: _colorSuperficieInicioSesion,
                      ),
                      child: _cargandoGoogle
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.network(
                                  'https://www.google.com/favicon.ico',
                                  width: 20,
                                  height: 20,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.g_mobiledata,
                                    size: 24,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Continuar con Google',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: _colorTextoInicioSesion,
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
                        Text(
                          '¿No tienes cuenta? ',
                          style: TextStyle(
                            color: _colorTextoSecundarioInicioSesion,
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
