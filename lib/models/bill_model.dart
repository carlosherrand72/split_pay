import 'debtor_model.dart';

class ModeloCuenta {
  final String identificador;
  final String titulo;
  final double montoTotal;
  final List<ModeloDeudor> deudores;

  ModeloCuenta({
    required this.identificador,
    required this.titulo,
    required this.montoTotal,
    required this.deudores,
  });
}
