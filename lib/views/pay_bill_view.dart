import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/payment_controller.dart';

class VistaPagarCuenta extends StatefulWidget {
  const VistaPagarCuenta({super.key});

  @override
  State<VistaPagarCuenta> createState() => _EstadoVistaPagarCuenta();
}

class _EstadoVistaPagarCuenta extends State<VistaPagarCuenta> {
  final ControladorPagos _controladorPagos = ControladorPagos();
  late double _saldoAUtilizar;

  @override
  void initState() {
    super.initState();
    _saldoAUtilizar = _controladorPagos.saldoDisponible;
  }

  @override
  Widget build(BuildContext contexto) {
    final restante = _controladorPagos.calcularRestante(_saldoAUtilizar);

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
                    const Expanded(
                      child: Text(
                        'Confirmar Pago',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Tarjeta total a pagar ──
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: TemaAplicacion.colorSuperficie,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TemaAplicacion.colorBorde),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Total a Pagar',
                        style: TextStyle(
                            color: TemaAplicacion.colorTextoSecundario),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'RD\$ ${_controladorPagos.deudaTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Cuenta: Cena en Bella Vista (Carlos H.)',
                        style: TextStyle(
                            color: TemaAplicacion.colorTextoSecundario),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Tu Saldo Disponible: RD\$ ${_controladorPagos.saldoDisponible.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 8),

                // ── Slider de saldo ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: TemaAplicacion.colorSuperficie,
                    borderRadius: TemaAplicacion.bordeRedondeado,
                    border: Border.all(color: TemaAplicacion.colorBorde),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Usar de mi saldo: RD\$ ${_saldoAUtilizar.toInt()}',
                        style: const TextStyle(
                            color: TemaAplicacion.colorTextoPrimario),
                      ),
                      Slider(
                        value: _saldoAUtilizar,
                        min: 0,
                        max: _controladorPagos.saldoDisponible,
                        divisions: 8,
                        activeColor: TemaAplicacion.colorPrimario,
                        onChanged: (valor) =>
                            setState(() => _saldoAUtilizar = valor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Restante ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: TemaAplicacion.colorAzulSuave,
                    borderRadius: TemaAplicacion.bordeRedondeado,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Restante por Pago Simulado:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                      Text(
                        'RD\$ ${restante.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: TemaAplicacion.colorPrimario,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ── Botón pagar ──
                ElevatedButton(
                  onPressed: () =>
                      _controladorPagos.ejecutarPagoSimulado(contexto),
                  child: const Text('Autorizar y Pagar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
