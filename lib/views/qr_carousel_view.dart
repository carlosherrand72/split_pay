import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../widgets/chip_estado.dart';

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
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : Center(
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
                              border:
                                  Border.all(color: TemaAplicacion.colorBorde),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back,
                                  color: TemaAplicacion.colorTextoPrimario),
                              onPressed: () => Navigator.pop(contexto),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _tituloCuenta,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: TemaAplicacion.colorTextoPrimario,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      const Center(
                        child: Text(
                          'Desliza para presentar cada QR',
                          style: TextStyle(
                              color: TemaAplicacion.colorTextoSecundario,
                              fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Carrusel de QR ──
                      SizedBox(
                        height: 400,
                        child: PageView.builder(
                          controller: _controladorPaginas,
                          itemCount: _deudores.length,
                          itemBuilder: (contexto, indice) {
                            final deudor = _deudores[indice];
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: TemaAplicacion.colorSuperficie,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: TemaAplicacion.colorBorde),
                              ),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    deudor.nombre,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: TemaAplicacion.colorTextoPrimario,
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
                                      border: Border.all(
                                          color: TemaAplicacion.colorBorde),
                                      borderRadius:
                                          TemaAplicacion.bordeRedondeado,
                                    ),
                                    child: const Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 160,
                                      color: TemaAplicacion.colorTextoPrimario,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ChipEstado(estado: deudor.estado),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Resumen en vivo ──
                      const Text(
                        'Resumen de la Cuenta en Vivo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                      const SizedBox(height: 12),

                      for (final deudor in _deudores)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: TemaAplicacion.colorSuperficie,
                            borderRadius: TemaAplicacion.bordeRedondeado,
                            border:
                                Border.all(color: TemaAplicacion.colorBorde),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: TemaAplicacion.colorAzulSuave,
                                child: Text(
                                  deudor.nombre[0],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: TemaAplicacion.colorPrimario,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      deudor.nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color:
                                            TemaAplicacion.colorTextoPrimario,
                                      ),
                                    ),
                                    Text(
                                      'RD\$ ${deudor.monto.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color:
                                            TemaAplicacion.colorTextoSecundario,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ChipEstado(estado: deudor.estado),
                            ],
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
