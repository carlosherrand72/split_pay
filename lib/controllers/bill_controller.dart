import '../models/bill_model.dart';
import '../models/debtor_model.dart';

class ControladorCuentas {
  // Datos de ejemplo para demostración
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

  List<ModeloCuenta> obtenerCuentasRecientes() {
    return [
      ModeloCuenta(
        identificador: '101',
        titulo: 'Cena en Bella Vista',
        montoTotal: 1800.0,
        deudores: obtenerDeudoresDeEjemplo(),
      ),
    ];
  }
}
