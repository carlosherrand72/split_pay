import '../models/movement_model.dart';
import '../services/firebase_service.dart';

/// Lógica de la billetera simulada: recargas y movimientos.
class ControladorBilletera {
  final ServicioFirebase _servicio = ServicioFirebase();

  /// Tope por recarga (es dinero simulado, pero igual ponemos un límite).
  static const double montoMaximo = 10000;

  /// Montos rápidos que se ofrecen en la hoja de recarga.
  static const List<int> montosRapidos = [500, 1000, 2000, 5000];

  /// Devuelve un mensaje de error, o null si el monto es válido.
  String? validarMonto(String? texto) {
    if (texto == null || texto.trim().isEmpty) return 'Ingresa un monto';
    final monto = double.tryParse(texto.trim().replaceAll(',', '.'));
    if (monto == null || monto <= 0) return 'Monto inválido';
    if (monto > montoMaximo) {
      return 'Máximo RD\$ ${montoMaximo.toStringAsFixed(0)} por recarga';
    }
    return null;
  }

  /// Convierte el texto ya validado a número.
  double convertirMonto(String texto) =>
      double.parse(texto.trim().replaceAll(',', '.'));

  Future<void> recargar(double monto) => _servicio.recargarSaldo(monto);

  Stream<List<ModeloMovimiento>> escucharMovimientos() =>
      _servicio.escucharMovimientos();
}
