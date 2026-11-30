import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Etiqueta pequeña con el estado de un participante:
/// 'Pagado' (verde), 'Parcial' (azul) o 'Pendiente' (amarillo).
class ChipEstado extends StatelessWidget {
  final String estado;

  const ChipEstado({super.key, required this.estado});

  @override
  Widget build(BuildContext contexto) {
    final (Color fondo, Color texto) = switch (estado) {
      'Pagado' => (TemaAplicacion.colorPagadoFondo, TemaAplicacion.colorPagado),
      'Parcial' => (
        TemaAplicacion.colorParcialFondo,
        TemaAplicacion.colorParcial,
      ),
      _ => (TemaAplicacion.colorPendienteFondo, TemaAplicacion.colorPendiente),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: texto,
        ),
      ),
    );
  }
}
