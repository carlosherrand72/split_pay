import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';

/// Diálogo para pedir el enlace de "crear contraseña nueva".
/// Se usa en el Login (olvidé mi contraseña) y en el Perfil (cambiar contraseña).
class DialogoRecuperarContrasena extends StatefulWidget {
  final String correoInicial;
  final bool correoEditable;

  const DialogoRecuperarContrasena({
    super.key,
    this.correoInicial = '',
    this.correoEditable = true,
  });

  static Future<void> mostrar(
    BuildContext contexto, {
    String correoInicial = '',
    bool correoEditable = true,
  }) {
    return showDialog<void>(
      context: contexto,
      builder: (_) => DialogoRecuperarContrasena(
        correoInicial: correoInicial,
        correoEditable: correoEditable,
      ),
    );
  }

  @override
  State<DialogoRecuperarContrasena> createState() =>
      _EstadoDialogoRecuperarContrasena();
}

class _EstadoDialogoRecuperarContrasena
    extends State<DialogoRecuperarContrasena> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorAuth = ControladorAutenticacion();
  late final TextEditingController _controladorCorreo = TextEditingController(
    text: widget.correoInicial,
  );

  bool _enviando = false;
  bool _enviado = false;
  String? _error;

  @override
  void dispose() {
    _controladorCorreo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _error = null;
    });

    final error = await _controladorAuth.enviarRecuperacion(
      _controladorCorreo.text,
    );

    if (!mounted) return; // el diálogo pudo cerrarse mientras esperábamos
    setState(() {
      _enviando = false;
      _error = error;
      _enviado = error == null;
    });
  }

  @override
  Widget build(BuildContext contexto) {
    // Paso 2: ya se envió el enlace
    if (_enviado) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.mark_email_read_outlined, size: 40),
        title: const Text('Revisa tu correo'),
        content: Text(
          'Si hay una cuenta con ${_controladorCorreo.text.trim()}, '
          'te enviamos un enlace para crear una contraseña nueva.\n\n'
          'Revisa también la carpeta de spam.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(contexto),
            child: const Text('Entendido'),
          ),
        ],
      );
    }

    // Paso 1: pedir el correo
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Recuperar contraseña'),
      content: Form(
        key: _claveFormulario,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escribe tu correo y te enviaremos un enlace para '
              'crear una contraseña nueva.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorCorreo,
              enabled: widget.correoEditable && !_enviando,
              keyboardType: TextInputType.emailAddress,
              validator: (valor) =>
                  _controladorAuth.validarCorreo(valor?.trim()),
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _enviando ? null : () => Navigator.pop(contexto),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _enviando ? null : _enviar,
          child: _enviando
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Enviar enlace'),
        ),
      ],
    );
  }
}
