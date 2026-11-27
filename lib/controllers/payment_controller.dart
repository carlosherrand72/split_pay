import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../services/firebase_service.dart';

/// Lo que viaja dentro de un QR de SplitPay: qué cuenta y qué persona.
class CodigoPago {
  final String cuentaId;
  final String deudorId;

  const CodigoPago(this.cuentaId, this.deudorId);
}

class ControladorPagos {
  final ServicioFirebase _servicio = ServicioFirebase();

  static const String _prefijo = 'splitpay';

  /// Texto que se guarda en el QR: `splitpay:<cuentaId>:<deudorId>`.
  /// Solo lleva IDs: el monto se lee de Firestore, así nadie puede
  /// cambiar lo que paga editando el QR.
  static String generarCodigo(String cuentaId, String deudorId) {
    return '$_prefijo:$cuentaId:$deudorId';
  }

  /// Lee un texto escaneado. Devuelve null si no es un QR de SplitPay.
  static CodigoPago? leerCodigo(String? texto) {
    if (texto == null) return null;
    final partes = texto.trim().split(':');
    if (partes.length != 3 || partes[0] != _prefijo) return null;
    if (partes[1].isEmpty || partes[2].isEmpty) return null;
    return CodigoPago(partes[1], partes[2]);
  }

  /// true si este puesto ya lo tomó otra persona (y yo no soy el creador).
  bool esPuestoDeOtro(ModeloCuenta cuenta, ModeloDeudor deudor) {
    final uid = _servicio.uidActual;
    if (uid == null || cuenta.creadorUid == uid) return false;
    return deudor.ocupadoPorOtro(uid);
  }

  // Saldo simulado del usuario, en tiempo real
  Stream<double> escucharSaldo() => _servicio.escucharSaldo();

  // Buscar la cuenta en Firestore
  Future<ModeloCuenta?> obtenerCuenta(String cuentaId) {
    return _servicio.obtenerCuentaPorId(cuentaId);
  }

  // Buscar a la persona dentro de la cuenta
  ModeloDeudor? buscarDeudor(ModeloCuenta cuenta, String deudorId) {
    for (final deudor in cuenta.deudores) {
      if (deudor.identificador == deudorId) return deudor;
    }
    return null;
  }

  // =============================================
  // ABONOS (pagar una parte o todo)
  // =============================================

  /// Convierte "1,250.50" o "1250,5" en número.
  double? convertirMonto(String? texto) {
    if (texto == null) return null;
    final limpio = texto.trim().replaceAll(' ', '');
    // Si trae coma y punto, la coma es de miles: "1,250.50"
    final normal = limpio.contains('.')
        ? limpio.replaceAll(',', '')
        : limpio.replaceAll(',', '.');
    return double.tryParse(normal);
  }

  /// Revisa el monto escrito. Devuelve el error o null si está bien.
  String? validarAbono(String? texto, ModeloDeudor deudor, double? saldo) {
    final abono = convertirMonto(texto);
    if (abono == null || abono <= 0) return 'Escribe un monto válido';

    final valor = ModeloDeudor.redondear(abono);
    if (valor > deudor.restante) {
      return 'Solo debes RD\$ ${deudor.restante.toStringAsFixed(2)}';
    }
    if (valor < deudor.minimoPermitido) {
      return 'El abono mínimo es RD\$ ${deudor.minimoPermitido.toStringAsFixed(2)}';
    }
    if (saldo != null && saldo < valor) return 'Tu saldo no alcanza';
    return null;
  }

  /// Pide confirmación y registra el abono en Firestore.
  /// Devuelve true si el pago se hizo.
  Future<bool> pagar(
    BuildContext contexto,
    ModeloCuenta cuenta,
    ModeloDeudor deudor,
    double abono,
  ) async {
    final completo = ModeloDeudor.redondear(abono) >= deudor.restante;
    final queda = ModeloDeudor.redondear(deudor.restante - abono);

    final confirmar = await showDialog<bool>(
      context: contexto,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(completo ? 'Confirmar pago' : 'Confirmar abono'),
        content: Text(
          completo
              ? '¿Pagar RD\$ ${abono.toStringAsFixed(2)} '
                  'de "${cuenta.titulo}"? Con esto terminas tu parte.'
              : '¿Abonar RD\$ ${abono.toStringAsFixed(2)} '
                  'a "${cuenta.titulo}"?\n'
                  'Te quedarán RD\$ ${queda.toStringAsFixed(2)} por pagar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(completo ? 'Pagar' : 'Abonar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !contexto.mounted) return false;

    try {
      // La transacción comprueba todo (cuenta, deuda, mínimo, saldo)
      // y mueve el dinero simulado en un solo paso.
      await _servicio.pagarDeudor(
        cuenta.identificador,
        deudor.identificador,
        abono,
      );

      if (contexto.mounted) {
        _avisar(
          contexto,
          completo
              ? '¡Listo! Pagaste tu parte completa'
              : 'Abono realizado. Te faltan RD\$ ${queda.toStringAsFixed(2)}',
          color: TemaAplicacion.colorPagado,
        );
      }
      return true;
    } catch (e) {
      final error = e.toString();
      String mensaje = 'No se pudo realizar el pago';
      if (error.contains('saldo-insuficiente')) {
        mensaje = 'Tu saldo no alcanza para pagar esto';
      } else if (error.contains('ya-pagado')) {
        mensaje = 'Esta parte ya estaba pagada';
      } else if (error.contains('excede-deuda')) {
        mensaje = 'El monto es mayor que lo que debes. '
            'Puede que alguien haya abonado hace un momento';
      } else if (error.contains('abono-minimo')) {
        mensaje = 'El abono es menor que el mínimo permitido';
      } else if (error.contains('puesto-ocupado')) {
        mensaje = 'Esta parte ya la está pagando otra persona';
      } else if (error.contains('cuenta-no-existe')) {
        mensaje = 'Esta cuenta ya no existe';
      }
      if (contexto.mounted) _avisar(contexto, mensaje);
      return false;
    }
  }

  void _avisar(BuildContext contexto, String mensaje, {Color? color}) {
    if (!contexto.mounted) return;
    ScaffoldMessenger.of(contexto).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: color),
    );
  }
}
