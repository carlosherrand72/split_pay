import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';

class VistaCarruselQr extends StatefulWidget {
  const VistaCarruselQr({super.key});

  @override
  State<VistaCarruselQr> createState() => _EstadoVistaCarruselQr();
}

class _EstadoVistaCarruselQr extends State<VistaCarruselQr> {
  final PageController _controladorPaginas = PageController(
    viewportFraction: 0.85,
  );
  final ControladorCuentas _controladorCuentas = ControladorCuentas();
  List<ModeloDeudor> _deudores = [];
  String _tituloCuenta = 'Cobro Grupal';
  bool _cargando = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final cuentaId = ModalRoute.of(context)?.settings.arguments as String?;

    if (cuentaId != null) {
      final cuenta = await _controladorCuentas.obtenerCuenta(cuentaId);
      if (cuenta != null && mounted) {
        setState(() {
          _deudores = cuenta.deudores;
          _tituloCuenta = cuenta.titulo;
          _cargando = false;
        });
        return;
      }
    }

    // Fallback: si no se pasó ID, usar datos de ejemplo
    if (mounted) {
      setState(() {
        _deudores = _controladorCuentas.obtenerDeudoresDeEjemplo();
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      appBar: AppBar(title: Text(_tituloCuenta)),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Desliza para presentar cada QR',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 380,
                      child: PageView.builder(
                        controller: _controladorPaginas,
                        itemCount: _deudores.length,
                        itemBuilder: (contexto, indice) {
                          final deudor = _deudores[indice];
                          return Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    deudor.nombre,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'RD\$ ${deudor.monto.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: TemaAplicacion.colorPrimario,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black26),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 160,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Chip(
                                    label: Text(deudor.estado),
                                    backgroundColor: deudor.estado == 'Pagado'
                                        ? Colors.green.shade100
                                        : Colors.orange.shade100,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Resumen de la Cuenta en Vivo',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _deudores.length,
                        itemBuilder: (contexto, indice) {
                          final deudor = _deudores[indice];
                          return ListTile(
                            leading: CircleAvatar(child: Text(deudor.nombre[0])),
                            title: Text(deudor.nombre),
                            subtitle: Text('RD\$ ${deudor.monto.toStringAsFixed(2)}'),
                            trailing: Icon(
                              deudor.estado == 'Pagado'
                                  ? Icons.check_circle
                                  : Icons.access_time_filled,
                              color: deudor.estado == 'Pagado'
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
