import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/payment_controller.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../widgets/chip_estado.dart';
import 'dashboard_view.dart' show formatearMonto;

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

  final _claveFormulario = GlobalKey<FormState>();
  final _controladorMonto = TextEditingController();
  bool _montoListo = false; // para llenarlo una sola vez

  @override
  void dispose() {
    _controladorMonto.dispose();
    super.dispose();
  }

  /// 600.0 -> "600"   |   612.5 -> "612.50"
  String _textoMonto(double valor) => valor == valor.roundToDouble()
      ? valor.toStringAsFixed(0)
      : valor.toStringAsFixed(2);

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
                              cuenta,
                              _codigo!.deudorId,
                            );
                      if (cuenta == null || deudor == null) {
                        return _mensaje(
                          Icons.error_outline,
                          'Esta cuenta no existe o fue eliminada.',
                        );
                      }
                      return StreamBuilder<double>(
                        stream: _controladorPagos.escucharSaldo(),
                        builder: (contexto, snapSaldo) =>
                            _detalle(contexto, cuenta, deudor, snapSaldo.data),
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

  Widget _detalle(
    BuildContext contexto,
    ModeloCuenta cuenta,
    ModeloDeudor deudor,
    double? saldo,
  ) {
    final yaPagado = deudor.estaPagado;
    // Si otra persona ya empezó a pagar este puesto, no se puede usar
    final ocupado =
        !yaPagado && _controladorPagos.esPuestoDeOtro(cuenta, deudor);
    final bloqueado = yaPagado || ocupado;
    final cobrador = cuenta.creadorNombre.isNotEmpty
        ? cuenta.creadorNombre
        : 'Otro usuario';

    // La primera vez proponemos pagar todo lo que falta
    if (!_montoListo && !yaPagado) {
      _controladorMonto.text = _textoMonto(deudor.restante);
      _montoListo = true;
    }

    final abono = _controladorPagos.convertirMonto(_controladorMonto.text);
    final esTodo =
        abono != null && ModeloDeudor.redondear(abono) >= deudor.restante;
    final insuficiente = saldo != null && abono != null && saldo < abono;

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
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: TemaAplicacion.colorTextoPrimario,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cobra: $cobrador',
                style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
              ),
              const SizedBox(height: 20),
              Text(
                deudor.montoPagado > 0 && !yaPagado ? 'Te falta' : 'Tu parte',
                style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
              ),
              const SizedBox(height: 4),
              Text(
                formatearMonto(yaPagado ? deudor.monto : deudor.restante),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: TemaAplicacion.colorTextoPrimario,
                ),
              ),
              if (deudor.montoPagado > 0 && !yaPagado) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: deudor.montoPagado / deudor.monto,
                    minHeight: 8,
                    backgroundColor: TemaAplicacion.colorAzulSuave,
                    color: TemaAplicacion.colorPrimario,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ya pagaste ${formatearMonto(deudor.montoPagado)} '
                  'de ${formatearMonto(deudor.monto)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: TemaAplicacion.colorTextoSecundario,
                  ),
                ),
              ],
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
            style: TextStyle(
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
              Text(
                'Tu saldo disponible',
                style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
              ),
              Text(
                saldo == null ? '...' : formatearMonto(saldo),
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

        if (ocupado) ...[
          const SizedBox(height: 16),
          Text(
            'Esta parte ya la está pagando ${deudor.nombre}. '
            'Pide al que cobra el QR de tu parte.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
          ),
        ],

        if (!bloqueado) ...[
          const SizedBox(height: 20),
          Text(
            '¿Cuánto vas a pagar?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: TemaAplicacion.colorTextoPrimario,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final opcion in _opcionesRapidas(deudor))
                ChoiceChip(
                  label: Text(opcion.etiqueta),
                  selected:
                      abono != null &&
                      ModeloDeudor.redondear(abono) == opcion.monto,
                  onSelected: _pagando
                      ? null
                      : (_) => setState(
                          () => _controladorMonto.text = _textoMonto(
                            opcion.monto,
                          ),
                        ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Form(
            key: _claveFormulario,
            child: TextFormField(
              controller: _controladorMonto,
              enabled: !_pagando,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}), // actualiza el botón
              validator: (texto) =>
                  _controladorPagos.validarAbono(texto, deudor, saldo),
              decoration: InputDecoration(
                labelText: 'Monto (RD\$)',
                helperText:
                    'Mínimo ${formatearMonto(deudor.minimoPermitido)}'
                    ' · máximo ${formatearMonto(deudor.restante)}',
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: bloqueado || _pagando
              ? null
              : () async {
                  if (!_claveFormulario.currentState!.validate()) return;
                  final monto = _controladorPagos.convertirMonto(
                    _controladorMonto.text,
                  )!;
                  setState(() => _pagando = true);
                  final pagado = await _controladorPagos.pagar(
                    contexto,
                    cuenta,
                    deudor,
                    monto,
                  );
                  if (!mounted) return;
                  setState(() => _pagando = false);
                  if (pagado) Navigator.pop(context);
                },
          child: _pagando
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  yaPagado
                      ? 'Esta parte ya está pagada'
                      : ocupado
                      ? 'Parte de otra persona'
                      : abono == null
                      ? 'Escribe un monto'
                      : esTodo
                      ? 'Pagar todo ${formatearMonto(abono)}'
                      : 'Abonar ${formatearMonto(abono)}',
                ),
        ),
      ],
    );
  }

  /// Botones rápidos: 25 %, 50 % y "Todo" (solo los que cumplen el mínimo).
  List<({String etiqueta, double monto})> _opcionesRapidas(
    ModeloDeudor deudor,
  ) {
    final falta = deudor.restante;
    final opciones = <({String etiqueta, double monto})>[];
    for (final porcentaje in [25, 50]) {
      final monto = ModeloDeudor.redondear(falta * porcentaje / 100);
      if (monto >= ModeloDeudor.abonoMinimo && monto < falta) {
        opciones.add((etiqueta: '$porcentaje %', monto: monto));
      }
    }
    opciones.add((etiqueta: 'Todo', monto: falta));
    return opciones;
  }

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
            style: TextStyle(color: TemaAplicacion.colorTextoSecundario),
          ),
          if (boton != null) ...[const SizedBox(height: 20), boton],
        ],
      ),
    );
  }
}
