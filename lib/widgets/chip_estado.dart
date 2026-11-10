import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Etiqueta pequeña que muestra si un participante ya pagó o está pendiente.
class ChipEstado extends StatelessWidget {
  final String estado; // 'Pagado' o 'Pendiente'

  const ChipEstado({super.key, required this.estado});

  @override
  Widget build(BuildContext contexto) {
    final pagado = estado == 'Pagado';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: pagado ? TemaAplicacion.colorPagadoFondo : TemaAplicacion.colorPendienteFondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: pagado ? TemaAplicacion.colorPagado : TemaAplicacion.colorPendiente,
        ),
      ),
    );
  }
}
