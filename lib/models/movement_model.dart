import 'package:cloud_firestore/cloud_firestore.dart';

/// Un movimiento del saldo simulado: recarga, pago o cobro.
class ModeloMovimiento {
  final String identificador;
  final String tipo; // 'recarga' | 'pago' | 'cobro'
  final double monto;
  final String descripcion;
  final DateTime? fecha; // null mientras el servidor aún no pone la hora

  ModeloMovimiento({
    required this.identificador,
    required this.tipo,
    required this.monto,
    required this.descripcion,
    this.fecha,
  });

  /// Los pagos restan al saldo; recargas y cobros suman.
  bool get esEntrada => tipo != 'pago';

  factory ModeloMovimiento.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final datos = doc.data() ?? {};
    final marca = datos['fecha'];
    return ModeloMovimiento(
      identificador: doc.id,
      tipo: datos['tipo'] ?? 'recarga',
      monto: (datos['monto'] ?? 0).toDouble(),
      descripcion: datos['descripcion'] ?? '',
      fecha: marca is Timestamp ? marca.toDate() : null,
    );
  }
}
