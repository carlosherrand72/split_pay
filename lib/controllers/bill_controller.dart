import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../services/firebase_service.dart';

class ControladorCuentas {
  final ServicioFirebase _servicio = ServicioFirebase();

  Future<String> crearCuenta({
    required String titulo,
    required double montoTotal,
    required List<ModeloDeudor> deudores,
  }) async {
    final cuenta = ModeloCuenta(
      identificador: '',
      titulo: titulo,
      montoTotal: montoTotal,
      deudores: deudores,
    );
    return await _servicio.crearCuenta(cuenta);
  }

  Stream<List<ModeloCuenta>> obtenerCuentasStream() {
    return _servicio.obtenerCuentas();
  }

  Future<ModeloCuenta?> obtenerCuenta(String id) {
    return _servicio.obtenerCuentaPorId(id);
  }

  Stream<ModeloCuenta?> escucharCuenta(String id) {
    return _servicio.escucharCuenta(id);
  }

  Future<void> actualizarCuenta(String id, ModeloCuenta cuenta) {
    return _servicio.actualizarCuenta(id, cuenta);
  }

  Future<void> marcarPagado(String cuentaId, String deudorId) {
    return _servicio.marcarDeudorPagado(cuentaId, deudorId);
  }

  Future<void> eliminarCuenta(String id) {
    return _servicio.eliminarCuenta(id);
  }

  List<ModeloDeudor> obtenerDeudoresDeEjemplo() {
    return [
      ModeloDeudor(
        identificador: '1',
        nombre: 'Juan',
        monto: 350.0,
        estado: 'Pendiente',
      ),
      ModeloDeudor(
        identificador: '2',
        nombre: 'Pedro',
        monto: 600.0,
        estado: 'Pendiente',
      ),
      ModeloDeudor(
        identificador: '3',
        nombre: 'Lucas',
        monto: 850.0,
        estado: 'Pagado',
      ),
    ];
  }
}
