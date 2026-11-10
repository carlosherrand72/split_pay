import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class ControladorPagos {
  final ServicioFirebase _servicio = ServicioFirebase();
  final double deudaTotal = 1000.0;
  final double saldoDisponible = 400.0;

  double calcularRestante(double saldoUtilizado) {
    return deudaTotal - saldoUtilizado;
  }

  Future<void> ejecutarPagoSimulado(BuildContext contexto) async {
    // Mostrar diálogo de confirmación antes de pagar
    final confirmar = await showDialog<bool>(
      context: contexto,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Pago'),
        content: const Text(
          '¿Estás seguro de que deseas procesar este pago simulado?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmar == true && contexto.mounted) {
      ScaffoldMessenger.of(contexto).showSnackBar(
        const SnackBar(
          content: Text('✅ Pago simulado procesado con éxito'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(contexto);
    }
  }

  // Marcar deudor como pagado en Firestore
  Future<void> marcarPagado(String cuentaId, String deudorId) async {
    await _servicio.marcarDeudorPagado(cuentaId, deudorId);
  }
}
