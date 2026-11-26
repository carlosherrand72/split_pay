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

  /// Pide confirmación y marca la parte como pagada en Firestore.
  /// Devuelve true si el pago se hizo.
  Future<bool> pagar(
    BuildContext contexto,
    ModeloCuenta cuenta,
    ModeloDeudor deudor,
  ) async {
    final confirmar = await showDialog<bool>(
      context: contexto,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmar pago'),
        content: Text(
          '¿Pagar RD\$ ${deudor.monto.toStringAsFixed(2)} '
          'de "${cuenta.titulo}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Pagar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !contexto.mounted) return false;

    try {
      // La transacción comprueba todo (cuenta, pago repetido, saldo)
      // y mueve el dinero simulado en un solo paso.
      await _servicio.pagarDeudor(cuenta.identificador, deudor.identificador);

      if (contexto.mounted) {
        _avisar(contexto, 'Pago realizado con éxito',
            color: TemaAplicacion.colorPagado);
      }
      return true;
    } catch (e) {
      final error = e.toString();
      String mensaje = 'No se pudo realizar el pago';
      if (error.contains('saldo-insuficiente')) {
        mensaje = 'Tu saldo no alcanza para pagar esto';
      } else if (error.contains('ya-pagado')) {
        mensaje = 'Esta parte ya estaba pagada';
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
