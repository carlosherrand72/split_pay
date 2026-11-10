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
      appBar: AppBar(title: const Text('Confirmar Pago')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const Text(
                          'Total a Pagar',
                          style: TextStyle(color: Colors.grey),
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
                        const Text('Cuenta: Cena en Bella Vista (Carlos H.)'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Tu Saldo Disponible: RD\$ ${_controladorPagos.saldoDisponible.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Usar de mi saldo: RD\$ ${_saldoAUtilizar.toInt()}'),
                        Slider(
                          value: _saldoAUtilizar,
                          min: 0,
                          max: _controladorPagos.saldoDisponible,
                          divisions: 8,
                          onChanged: (valor) {
                            setState(() {
                              _saldoAUtilizar = valor;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  color: const Color(0xFFDEEBFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Restante por Pago Simulado:',
                          style: TextStyle(fontWeight: FontWeight.bold),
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
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => _controladorPagos.ejecutarPagoSimulado(contexto),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TemaAplicacion.colorPrimario,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Autorizar y Pagar',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
