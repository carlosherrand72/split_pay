import 'package:flutter/material.dart';

class ControladorPagos {
  final double deudaTotal = 1000.0;
  final double saldoDisponible = 400.0;

  double calcularRestante(double saldoUtilizado) {
    return deudaTotal - saldoUtilizado;
  }

  void ejecutarPagoSimulado(BuildContext contexto) {
    ScaffoldMessenger.of(contexto).showSnackBar(
      const SnackBar(content: Text('Pago simulado procesado con éxito')),
    );
    Navigator.pop(contexto);
  }
}
