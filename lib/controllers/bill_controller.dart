import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../services/firebase_service.dart';

class ControladorCuentas {
  final ServicioFirebase _servicio = ServicioFirebase();

  // CREAR - Guardar nueva cuenta en Firestore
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

  // LEER - Stream de cuentas en tiempo real
  Stream<List<ModeloCuenta>> obtenerCuentasStream() {
    return _servicio.obtenerCuentas();
  }

  // LEER - Obtener una cuenta específica
  Future<ModeloCuenta?> obtenerCuenta(String id) {
    return _servicio.obtenerCuentaPorId(id);
  }

  // LEER - Escuchar una cuenta en tiempo real
  Stream<ModeloCuenta?> escucharCuenta(String id) {
    return _servicio.escucharCuenta(id);
  }

  // ACTUALIZAR - Modificar cuenta
  Future<void> actualizarCuenta(String id, ModeloCuenta cuenta) {
    return _servicio.actualizarCuenta(id, cuenta);
  }

  // ACTUALIZAR - Marcar deudor como pagado
  Future<void> marcarPagado(String cuentaId, String deudorId) {
    return _servicio.marcarDeudorPagado(cuentaId, deudorId);
  }

  // ELIMINAR - Borrar cuenta
  Future<void> eliminarCuenta(String id) {
    return _servicio.eliminarCuenta(id);
  }

  // Datos de ejemplo para demostración (fallback si no hay Firebase)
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
