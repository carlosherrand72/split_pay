import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/boton_tema.dart';

class VistaRegistro extends StatefulWidget {
  const VistaRegistro({super.key});

  @override
  State<VistaRegistro> createState() => _EstadoVistaRegistro();
}

class _EstadoVistaRegistro extends State<VistaRegistro> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNombre = TextEditingController();
  final _controladorCorreo = TextEditingController();
  final _controladorContrasena = TextEditingController();
  final _controladorConfirmar = TextEditingController();
  final _controladorAuth = ControladorAutenticacion();
  bool _cargando = false;
  bool _mostrarContrasena = false;
  bool _mostrarConfirmarContrasena = false;

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    _controladorConfirmar.dispose();
    super.dispose();
  }

  void _registrar() async {
    if (_claveFormulario.currentState!.validate()) {
      setState(() => _cargando = true);

      final exito = await _controladorAuth.registrarUsuario(
        context,
        _controladorNombre.text.trim(),
        _controladorCorreo.text.trim(),
        _controladorContrasena.text,
      );

      if (mounted) {
        setState(() => _cargando = false);
        if (exito) {
          // Registro exitoso → verificar el correo antes de entrar
          Navigator.pushReplacementNamed(context, '/verificar-correo');
        }
      }
    }
  }

  String? _validarNombre(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'El nombre es obligatorio';
    }
    if (valor.trim().length < 2) {
      return 'Mínimo 2 caracteres';
    }
    return null;
  }

  String? _validarConfirmarContrasena(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (valor != _controladorContrasena.text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: TemaAplicacion.colorTextoPrimario,
        actions: const [BotonTema()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Form(
              key: _claveFormulario,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.person_add_rounded,
                    size: 64,
                    color: TemaAplicacion.colorPrimario,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Únete a SplitPay',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: TemaAplicacion.colorTextoPrimario,
                    ),
                  ),
                  Text(
                    'Crea tu cuenta para comenzar a dividir cuentas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: TemaAplicacion.colorTextoSecundario,
                    ),
                  ),
                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _controladorNombre,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    validator: _validarNombre,
                    decoration: InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: TemaAplicacion.colorSuperficie,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _controladorCorreo,
                    keyboardType: TextInputType.emailAddress,
                    validator: _controladorAuth.validarCorreo,
                    decoration: InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: TemaAplicacion.colorSuperficie,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _controladorContrasena,
                    obscureText: !_mostrarContrasena,
                    validator: _controladorAuth.validarContrasena,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _mostrarContrasena
                            ? 'Ocultar contraseña'
                            : 'Mostrar contraseña',
                        icon: Icon(
                          _mostrarContrasena
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(
                          () => _mostrarContrasena = !_mostrarContrasena,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: TemaAplicacion.colorSuperficie,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _controladorConfirmar,
                    obscureText: !_mostrarConfirmarContrasena,
                    validator: _validarConfirmarContrasena,
                    decoration: InputDecoration(
                      labelText: 'Confirmar contraseña',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        tooltip: _mostrarConfirmarContrasena
                            ? 'Ocultar contraseña'
                            : 'Mostrar contraseña',
                        icon: Icon(
                          _mostrarConfirmarContrasena
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(
                          () => _mostrarConfirmarContrasena =
                              !_mostrarConfirmarContrasena,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: TemaAplicacion.colorSuperficie,
                    ),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _cargando ? null : _registrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TemaAplicacion.colorPrimario,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
                            'Crear Cuenta',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '¿Ya tienes cuenta? ',
                        style: TextStyle(
                          color: TemaAplicacion.colorTextoSecundario,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(contexto),
                        child: const Text(
                          'Inicia Sesión',
                          style: TextStyle(
                            color: TemaAplicacion.colorPrimario,
                            fontWeight: FontWeight.bold,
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
    );
  }
}
