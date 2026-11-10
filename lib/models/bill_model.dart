import 'package:cloud_firestore/cloud_firestore.dart';
import 'debtor_model.dart';

class ModeloCuenta {
  final String identificador;
  final String titulo;
  final double montoTotal;
  final List<ModeloDeudor> deudores;
  final DateTime fechaCreacion;

  ModeloCuenta({
    required this.identificador,
    required this.titulo,
    required this.montoTotal,
    required this.deudores,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'montoTotal': montoTotal,
      'deudores': deudores.map((d) => d.toMap()).toList(),
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }

  // Crear desde un documento de Firestore
  factory ModeloCuenta.fromFirestore(DocumentSnapshot doc) {
    final datos = doc.data() as Map<String, dynamic>;
    return ModeloCuenta(
      identificador: doc.id,
      titulo: datos['titulo'] ?? '',
      montoTotal: (datos['montoTotal'] ?? 0).toDouble(),
      deudores: (datos['deudores'] as List<dynamic>? ?? [])
          .map((d) => ModeloDeudor.fromMap(d as Map<String, dynamic>))
          .toList(),
      fechaCreacion: (datos['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
