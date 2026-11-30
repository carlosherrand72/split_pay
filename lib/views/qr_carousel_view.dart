import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../controllers/payment_controller.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../widgets/chip_estado.dart';
import 'dashboard_view.dart' show formatearMonto;

/// Carrusel con un QR real por persona. Se actualiza en tiempo real:
/// cuando alguien paga, su tarjeta cambia a "Pagado" sola.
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

  String? _cuentaId;
  Stream<ModeloCuenta?>? _streamCuenta;
  bool _argumentosLeidos = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Creamos el stream una sola vez, no en cada build
    if (!_argumentosLeidos) {
      _argumentosLeidos = true;
      _cuentaId = ModalRoute.of(context)?.settings.arguments as String?;
      if (_cuentaId != null) {
        _streamCuenta = _controladorCuentas.escucharCuenta(_cuentaId!);
      }
    }
  }

  @override
  void dispose() {
    _controladorPaginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    // Sin cuenta: datos de ejemplo (sin QR real)
    if (_streamCuenta == null) {
      return _pantalla(
        contexto,
        'Cobro de ejemplo',
        _controladorCuentas.obtenerDeudoresDeEjemplo(),
      );
    }

    return StreamBuilder<ModeloCuenta?>(
      stream: _streamCuenta,
      builder: (contexto, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final cuenta = snapshot.data;
        if (cuenta == null) {
          return _pantalla(contexto, 'Cuenta no encontrada', const []);
        }
        return _pantalla(contexto, cuenta.titulo, cuenta.deudores);
      },
    );
  }

  Widget _pantalla(
    BuildContext contexto,
    String titulo,
    List<ModeloDeudor> deudores,
  ) {
    final pagados = deudores.where((d) => d.estado == 'Pagado').length;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
                    Expanded(
                      child: Text(
                        titulo,
                        style: TextStyle(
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

                Center(
                  child: Text(
                    deudores.isEmpty
                        ? 'Esta cuenta ya no existe'
                        : 'Desliza y muestra a cada persona su QR · '
                              '$pagados de ${deudores.length} pagado',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TemaAplicacion.colorTextoSecundario,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (deudores.isNotEmpty)
                  SizedBox(
                    height: 440,
                    child: PageView.builder(
                      controller: _controladorPaginas,
                      itemCount: deudores.length,
                      itemBuilder: (contexto, indice) =>
                          _tarjetaQr(deudores[indice]),
                    ),
                  ),
                const SizedBox(height: 24),

                if (deudores.isNotEmpty) ...[
                  Text(
                    'Resumen de la Cuenta en Vivo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: TemaAplicacion.colorTextoPrimario,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final deudor in deudores) _filaResumen(deudor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaQr(ModeloDeudor deudor) {
    final pagado = deudor.estado == 'Pagado';
    final codigo = _cuentaId == null
        ? null
        : ControladorPagos.generarCodigo(_cuentaId!, deudor.identificador);

    Widget centro;
    if (pagado) {
      centro = Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: TemaAplicacion.colorPagadoFondo,
          borderRadius: TemaAplicacion.bordeRedondeado,
        ),
        child: const Icon(
          Icons.check_circle,
          size: 96,
          color: TemaAplicacion.colorPagado,
        ),
      );
    } else if (codigo != null) {
      centro = QrImageView(
        data: codigo,
        version: QrVersions.auto,
        size: 200,
        backgroundColor: Colors.white,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF101B35),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF101B35),
        ),
      );
    } else {
      // Datos de ejemplo: no hay cuenta real que codificar
      centro = Icon(
        Icons.qr_code_2_rounded,
        size: 180,
        color: TemaAplicacion.colorBorde,
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TemaAplicacion.colorSuperficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaAplicacion.colorBorde),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            deudor.nombre,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: TemaAplicacion.colorTextoPrimario,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'RD\$ ${deudor.monto.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: TemaAplicacion.colorPrimario,
            ),
          ),
          // Si ya abonó una parte, el mismo QR sirve para el resto
          if (deudor.estado == 'Parcial')
            Text(
              'Pagó ${formatearMonto(deudor.montoPagado)} · '
              'faltan ${formatearMonto(deudor.restante)}',
              style: TextStyle(
                fontSize: 13,
                color: TemaAplicacion.colorTextoSecundario,
              ),
            ),
          const SizedBox(height: 16),
          centro,
          const SizedBox(height: 12),
          ChipEstado(estado: deudor.estado),
          // El código en texto, por si no se puede usar la cámara
          if (codigo != null && !pagado) ...[
            const SizedBox(height: 8),
            SelectableText(
              codigo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: TemaAplicacion.colorTextoSecundario,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filaResumen(ModeloDeudor deudor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: TemaAplicacion.colorSuperficie,
        borderRadius: TemaAplicacion.bordeRedondeado,
        border: Border.all(color: TemaAplicacion.colorBorde),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: TemaAplicacion.colorAzulSuave,
            child: Text(
              deudor.nombre.isNotEmpty ? deudor.nombre[0] : '?',
              style: TextStyle(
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
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                Text(
                  deudor.estado == 'Parcial'
                      ? '${formatearMonto(deudor.montoPagado)} de '
                            '${formatearMonto(deudor.monto)}'
                      : 'RD\$ ${deudor.monto.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: TemaAplicacion.colorTextoSecundario,
                  ),
                ),
              ],
            ),
          ),
          ChipEstado(estado: deudor.estado),
        ],
      ),
    );
  }
}
