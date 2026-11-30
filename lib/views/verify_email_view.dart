import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';

/// Pantalla que pide verificar el correo antes de entrar al Dashboard.
class VistaVerificarCorreo extends StatefulWidget {
  const VistaVerificarCorreo({super.key});

  @override
  State<VistaVerificarCorreo> createState() => _EstadoVistaVerificarCorreo();
}

class _EstadoVistaVerificarCorreo extends State<VistaVerificarCorreo> {
  final _controladorAuth = ControladorAutenticacion();
  bool _comprobando = false;
  bool _reenviando = false;

  Future<void> _comprobar() async {
    setState(() => _comprobando = true);
    await _controladorAuth.comprobarVerificacion(context);
    if (mounted) setState(() => _comprobando = false);
  }

  Future<void> _reenviar() async {
    setState(() => _reenviando = true);
    await _controladorAuth.reenviarVerificacion(context);
    if (mounted) setState(() => _reenviando = false);
  }

  @override
  Widget build(BuildContext contexto) {
    final correo = _controladorAuth.correoActual();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: TemaAplicacion.colorAzulSuave,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.mark_email_unread_outlined,
                        size: 36,
                        color: TemaAplicacion.colorPrimario,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Verifica tu correo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: TemaAplicacion.colorTextoPrimario,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Te enviamos un enlace de verificación a\n$correo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: TemaAplicacion.colorTextoSecundario,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: TemaAplicacion.colorSuperficie,
                      borderRadius: TemaAplicacion.bordeRedondeado,
                      border: Border.all(color: TemaAplicacion.colorBorde),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Paso(
                          numero: '1',
                          texto: 'Abre tu bandeja de entrada (revisa también Spam)',
                        ),
                        SizedBox(height: 10),
                        _Paso(
                          numero: '2',
                          texto: 'Toca el enlace del correo de SplitPay',
                        ),
                        SizedBox(height: 10),
                        _Paso(
                          numero: '3',
                          texto: 'Vuelve aquí y toca "Ya verifiqué"',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  ElevatedButton(
                    onPressed: _comprobando ? null : _comprobar,
                    child: _comprobando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Ya verifiqué'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _reenviando ? null : _reenviar,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reenviar correo'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () =>
                        _controladorAuth.salirDeVerificacion(contexto),
                    child: const Text('Usar otra cuenta'),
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

class _Paso extends StatelessWidget {
  final String numero;
  final String texto;

  const _Paso({required this.numero, required this.texto});

  @override
  Widget build(BuildContext contexto) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: TemaAplicacion.colorAzulSuave,
          child: Text(
            numero,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TemaAplicacion.colorPrimario,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 14,
              color: TemaAplicacion.colorTextoPrimario,
            ),
          ),
        ),
      ],
    );
  }
}
