import 'package:cloud_firestore/cloud_firestore.dart';

class ModeloUsuario {
  final String identificador;
  final String nombre;
  final String correo;
  final double saldoSimulado;

  ModeloUsuario({
    required this.identificador,
    required this.nombre,
    required this.correo,
    this.saldoSimulado = 5450.0,
  });

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'saldoSimulado': saldoSimulado,
    };
  }

  // Crear desde un documento de Firestore
  factory ModeloUsuario.fromFirestore(DocumentSnapshot doc) {
    final datos = doc.data() as Map<String, dynamic>;
    return ModeloUsuario(
      identificador: doc.id,
      nombre: datos['nombre'] ?? '',
      correo: datos['correo'] ?? '',
      saldoSimulado: (datos['saldoSimulado'] ?? 5450.0).toDouble(),
    );
  }
}
