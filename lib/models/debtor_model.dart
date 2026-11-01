class ModeloDeudor {
  final String identificador;
  final String nombre;
  final double monto;
  final String estado; // 'Pendiente' o 'Pagado'

  ModeloDeudor({
    required this.identificador,
    required this.nombre,
    required this.monto,
    required this.estado,
  });
}
