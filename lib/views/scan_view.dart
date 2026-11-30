import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../config/app_theme.dart';
import '../controllers/payment_controller.dart';

/// Escáner de QR: lee el código de un amigo y abre la pantalla de pago.
class VistaEscanear extends StatefulWidget {
  const VistaEscanear({super.key});

  @override
  State<VistaEscanear> createState() => _EstadoVistaEscanear();
}

class _EstadoVistaEscanear extends State<VistaEscanear> {
  final _controladorCamara = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _abriendoPago = false; // evita abrir el pago varias veces
  String? _ultimoInvalido; // evita repetir el mismo aviso

  @override
  void dispose() {
    _controladorCamara.dispose();
    super.dispose();
  }

  void _alDetectar(BarcodeCapture captura) {
    if (_abriendoPago || captura.barcodes.isEmpty) return;
    _abrirPago(captura.barcodes.first.rawValue);
  }

  void _abrirPago(String? texto) {
    final codigo = ControladorPagos.leerCodigo(texto);

    if (codigo == null) {
      if (texto != _ultimoInvalido) {
        _ultimoInvalido = texto;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Este código no es de SplitPay')),
        );
      }
      return;
    }

    _abriendoPago = true;
    Navigator.pushReplacementNamed(context, '/pay-bill', arguments: codigo);
  }

  // Alternativa sin cámara: escribir o pegar el código
  Future<void> _escribirCodigo() async {
    final controlador = TextEditingController();
    final texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Escribir código'),
        content: TextField(
          controller: controlador,
          autofocus: true,
          enableInteractiveSelection: true,
          decoration: InputDecoration(
            hintText: 'splitpay:...',
            // Botón propio: no depende del menú de pegar del teclado
            suffixIcon: IconButton(
              tooltip: 'Pegar',
              icon: const Icon(Icons.content_paste),
              onPressed: () async {
                final datos = await Clipboard.getData(Clipboard.kTextPlain);
                if (datos?.text != null) controlador.text = datos!.text!;
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controlador.text),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    controlador.dispose();
    if (texto != null && mounted) {
      _ultimoInvalido = null;
      // Si pegaron un mensaje completo, buscamos solo el código dentro
      final encontrado = RegExp(r'splitpay:[^\s:]+:[^\s:]+').firstMatch(texto);
      _abrirPago(encontrado?.group(0) ?? texto);
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: TemaAplicacion.colorSuperficie,
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          border: Border.all(color: TemaAplicacion.colorBorde),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back,
                            color: TemaAplicacion.colorTextoPrimario,
                          ),
                          onPressed: () => Navigator.pop(contexto),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Escanear QR',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Apunta la cámara al QR que te muestra quien cobra',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TemaAplicacion.colorTextoSecundario,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          MobileScanner(
                            controller: _controladorCamara,
                            onDetect: _alDetectar,
                          ),
                          Center(
                            child: Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: TemaAplicacion.colorPrimarioClaro,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: _escribirCodigo,
                    icon: const Icon(Icons.keyboard, size: 18),
                    label: const Text('Escribir código'),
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
