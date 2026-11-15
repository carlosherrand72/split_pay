import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/payment_controller.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../widgets/chip_estado.dart';

/// Pantalla de pago: muestra lo que debes según el QR escaneado.
class VistaPagarCuenta extends StatefulWidget {
  const VistaPagarCuenta({super.key});

  @override
  State<VistaPagarCuenta> createState() => _EstadoVistaPagarCuenta();
}

class _EstadoVistaPagarCuenta extends State<VistaPagarCuenta> {
  final _controladorPagos = ControladorPagos();
  CodigoPago? _codigo;
  Future<ModeloCuenta?>? _futuroCuenta;
  bool _pagando = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Leemos el código que mandó el escáner (solo la primera vez)
    if (_futuroCuenta == null) {
      _codigo = ModalRoute.of(context)?.settings.arguments as CodigoPago?;
      if (_codigo != null) {
        _futuroCuenta = _controladorPagos.obtenerCuenta(_codigo!.cuentaId);
      }
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                // ── Encabezado ──
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: TemaAplicacion.colorSuperficie,
                        borderRadius: TemaAplicacion.bordeRedondeado,
                        border: Border.all(color: TemaAplicacion.colorBorde),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: TemaAplicacion.colorTextoPrimario),
                        onPressed: () => Navigator.pop(contexto),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Confirmar Pago',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (_codigo == null)
                  _mensaje(
                    Icons.qr_code_scanner,
                    'Escanea el código QR de una cuenta para pagar tu parte.',
                    boton: ElevatedButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(contexto, '/scan'),
                      child: const Text('Escanear QR'),
                    ),
                  )
                else
                  FutureBuilder<ModeloCuenta?>(
                    future: _futuroCuenta,
                    builder: (contexto, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final cuenta = snapshot.data;
                      final deudor = cuenta == null
                          ? null
                          : _controladorPagos.buscarDeudor(
                              cuenta, _codigo!.deudorId);
                      if (cuenta == null || deudor == null) {
                        return _mensaje(Icons.error_outline,
                            'Esta cuenta no existe o fue eliminada.');
                      }
                      return StreamBuilder<double>(
                        stream: _controladorPagos.escucharSaldo(),
                        builder: (contexto, snapSaldo) => _detalle(
                            contexto, cuenta, deudor, snapSaldo.data),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tarjeta con los datos del pago y el botón para pagar.
  Widget _detalle(BuildContext contexto, ModeloCuenta cuenta,
      ModeloDeudor deudor, double? saldo) {
    final yaPagado = deudor.estado == 'Pagado';
    final insuficiente = saldo != null && saldo < deudor.monto;
    final cobrador =
        cuenta.creadorNombre.isNotEmpty ? cuenta.creadorNombre : 'Otro usuario';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: TemaAplicacion.colorSuperficie,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: TemaAplicacion.colorBorde),
          ),
          child: Column(
            children: [
              Text(
                cuenta.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: TemaAplicacion.colorTextoPrimario,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cobra: $cobrador',
                style: const TextStyle(
                    color: TemaAplicacion.colorTextoSecundario),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tu parte',
                style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
              ),
              const SizedBox(height: 4),
              Text(
                'RD\$ ${deudor.monto.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: TemaAplicacion.colorTextoPrimario,
                ),
              ),
              const SizedBox(height: 12),
              ChipEstado(estado: deudor.estado),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TemaAplicacion.colorAzulSuave,
            borderRadius: TemaAplicacion.bordeRedondeado,
          ),
          child: Text(
            'Pagas como: ${deudor.nombre}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: TemaAplicacion.colorTextoPrimario,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TemaAplicacion.colorSuperficie,
            borderRadius: TemaAplicacion.bordeRedondeado,
            border: Border.all(
              color: insuficiente
                  ? TemaAplicacion.colorPendiente
                  : TemaAplicacion.colorBorde,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tu saldo disponible',
                style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
              ),
              Text(
                saldo == null ? '...' : 'RD\$ ${saldo.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: insuficiente
                      ? TemaAplicacion.colorPendiente
                      : TemaAplicacion.colorTextoPrimario,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: yaPagado || insuficiente || _pagando
              ? null
              : () async {
                  setState(() => _pagando = true);
                  final pagado =
                      await _controladorPagos.pagar(contexto, cuenta, deudor);
                  if (!mounted) return;
                  setState(() => _pagando = false);
                  if (pagado) Navigator.pop(context);
                },
          child: _pagando
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : Text(yaPagado
                  ? 'Esta parte ya está pagada'
                  : insuficiente
                      ? 'Saldo insuficiente'
                      : 'Pagar RD\$ ${deudor.monto.toStringAsFixed(2)}'),
        ),
      ],
    );
  }

  /// Mensaje centrado con ícono (sin código o cuenta no encontrada).
  Widget _mensaje(IconData icono, String texto, {Widget? boton}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icono, size: 56, color: TemaAplicacion.colorTextoSecundario),
          const SizedBox(height: 12),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(color: TemaAplicacion.colorTextoSecundario),
          ),
          if (boton != null) ...[const SizedBox(height: 20), boton],
        ],
      ),
    );
  }
}
