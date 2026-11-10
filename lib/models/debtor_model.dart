class ModeloDeudor {
  final String identificador;
  final String nombre;
  final double monto;
  String estado; // 'Pendiente' o 'Pagado'

  ModeloDeudor({
    required this.identificador,
    required this.nombre,
    required this.monto,
    this.estado = 'Pendiente',
  });

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'identificador': identificador,
      'nombre': nombre,
      'monto': monto,
      'estado': estado,
    };
  }

  // Crear desde un Map de Firestore
  factory ModeloDeudor.fromMap(Map<String, dynamic> mapa) {
    return ModeloDeudor(
      identificador: mapa['identificador'] ?? '',
      nombre: mapa['nombre'] ?? '',
      monto: (mapa['monto'] ?? 0).toDouble(),
      estado: mapa['estado'] ?? 'Pendiente',
    );
  }
}
