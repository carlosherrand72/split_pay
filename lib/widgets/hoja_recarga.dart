import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/wallet_controller.dart';

/// Hoja inferior para recargar saldo simulado.
/// Uso: await HojaRecarga.mostrar(contexto);
class HojaRecarga extends StatefulWidget {
  const HojaRecarga({super.key});

  static Future<void> mostrar(BuildContext contexto) {
    return showModalBottomSheet<void>(
      context: contexto,
      isScrollControlled: true, // sube con el teclado
      backgroundColor: TemaAplicacion.colorSuperficie,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const HojaRecarga(),
    );
  }

  @override
  State<HojaRecarga> createState() => _EstadoHojaRecarga();
}

class _EstadoHojaRecarga extends State<HojaRecarga> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorMonto = TextEditingController();
  final _controladorBilletera = ControladorBilletera();
  bool _guardando = false;

  @override
  void dispose() {
    _controladorMonto.dispose();
    super.dispose();
  }

  Future<void> _recargar() async {
    if (!_claveFormulario.currentState!.validate()) return;
    final monto = _controladorBilletera.convertirMonto(_controladorMonto.text);

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);

    try {
      await _controladorBilletera.recargar(monto);
      navegador.pop();
      mensajero.showSnackBar(
        SnackBar(
          content: Text('Recarga de RD\$ ${monto.toStringAsFixed(2)} exitosa'),
          backgroundColor: TemaAplicacion.colorPagado,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mensajero.showSnackBar(
        const SnackBar(
          content: Text('No se pudo recargar. Revisa tu conexión.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Padding(
      // El teclado empuja la hoja hacia arriba
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(contexto).viewInsets.bottom,
      ),
      child: Form(
        key: _claveFormulario,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recargar saldo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: TemaAplicacion.colorTextoPrimario,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Es dinero simulado: no se usa ninguna tarjeta.',
              style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final monto in ControladorBilletera.montosRapidos)
                  ActionChip(
                    label: Text('RD\$ $monto'),
                    onPressed: _guardando
                        ? null
                        : () => setState(
                              () => _controladorMonto.text = '$monto',
                            ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorMonto,
              enabled: !_guardando,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: _controladorBilletera.validarMonto,
              decoration: const InputDecoration(
                labelText: 'Otro monto (RD\$)',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _guardando ? null : _recargar,
              child: _guardando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Confirmar recarga'),
            ),
          ],
        ),
      ),
    );
  }
}
