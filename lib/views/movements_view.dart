import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/wallet_controller.dart';
import '../models/movement_model.dart';
import 'dashboard_view.dart' show formatearMonto;

/// Historial de movimientos del saldo: recargas, pagos y cobros.
class VistaMovimientos extends StatelessWidget {
  const VistaMovimientos({super.key});

  static const _meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return 'Ahora mismo';
    final hora = fecha.hour % 12 == 0 ? 12 : fecha.hour % 12;
    final minutos = fecha.minute.toString().padLeft(2, '0');
    final ampm = fecha.hour >= 12 ? 'p. m.' : 'a. m.';
    return '${fecha.day} ${_meses[fecha.month - 1]} ${fecha.year} · '
        '$hora:$minutos $ampm';
  }

  IconData _icono(String tipo) {
    switch (tipo) {
      case 'pago':
        return Icons.arrow_upward_rounded;
      case 'cobro':
        return Icons.arrow_downward_rounded;
      default:
        return Icons.add_card_rounded;
    }
  }

  String _titulo(String tipo) {
    switch (tipo) {
      case 'pago':
        return 'Pago';
      case 'cobro':
        return 'Cobro';
      default:
        return 'Recarga';
    }
  }

  @override
  Widget build(BuildContext contexto) {
    final controlador = ControladorBilletera();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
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
                          'Movimientos',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: TemaAplicacion.colorTextoPrimario,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: StreamBuilder<List<ModeloMovimiento>>(
                      stream: controlador.escucharMovimientos(),
                      builder: (contexto, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'No se pudieron cargar los movimientos.',
                              style: TextStyle(
                                color: TemaAplicacion.colorPendienteTexto,
                              ),
                            ),
                          );
                        }

                        final movimientos = snapshot.data ?? [];
                        if (movimientos.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.swap_vert_rounded,
                                  size: 48,
                                  color: TemaAplicacion.colorTextoSecundario,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Aún no tienes movimientos.\n'
                                  'Recarga saldo o paga una cuenta para verlos aquí.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: TemaAplicacion.colorTextoSecundario,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: movimientos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (contexto, i) =>
                              _tarjeta(movimientos[i]),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjeta(ModeloMovimiento m) {
    final color = m.esEntrada
        ? TemaAplicacion.colorPagado
        : const Color(0xFFDC2626);
    final fondo = m.esEntrada
        ? TemaAplicacion.colorPagadoFondo
        : const Color(0xFFFEE2E2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: TemaAplicacion.colorSuperficie,
        borderRadius: TemaAplicacion.bordeRedondeado,
        border: Border.all(color: TemaAplicacion.colorBorde),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: fondo,
            child: Icon(_icono(m.tipo), color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titulo(m.tipo),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                if (m.descripcion.isNotEmpty)
                  Text(
                    m.descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: TemaAplicacion.colorTextoSecundario,
                    ),
                  ),
                Text(
                  _formatearFecha(m.fecha),
                  style: TextStyle(
                    fontSize: 12,
                    color: TemaAplicacion.colorTextoSecundario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${m.esEntrada ? '+' : '−'} ${formatearMonto(m.monto)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
