import 'package:cloud_firestore/cloud_firestore.dart';
import 'debtor_model.dart';

class ModeloCuenta {
  final String identificador;
  final String titulo;
  final double montoTotal;
  final List<ModeloDeudor> deudores;
  final DateTime fechaCreacion;
  final String creadorUid; // uid del usuario que creó la cuenta (su dueño)
  final String creadorNombre; // nombre de quien cobra (se muestra al pagar)

  ModeloCuenta({
    required this.identificador,
    required this.titulo,
    required this.montoTotal,
    required this.deudores,
    this.creadorUid = '',
    this.creadorNombre = '',
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'montoTotal': montoTotal,
      'deudores': deudores.map((d) => d.toMap()).toList(),
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
      'creadorUid': creadorUid,
      'creadorNombre': creadorNombre,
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
      creadorUid: datos['creadorUid'] ?? '',
      creadorNombre: datos['creadorNombre'] ?? '',
      fechaCreacion: (datos['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
