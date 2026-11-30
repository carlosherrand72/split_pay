import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Logo de SplitPay: una moneda partida en dos mitades que se separan.
/// Se dibuja con código (CustomPainter), así no hace falta ningún archivo de imagen.
class LogoSplitPay extends StatelessWidget {
  final double tamano;
  final Color colorSuperior;
  final Color colorInferior;

  const LogoSplitPay({
    super.key,
    this.tamano = 56,
    this.colorSuperior = TemaAplicacion.colorPrimario,
    this.colorInferior = TemaAplicacion.colorPrimarioClaro,
  });

  @override
  Widget build(BuildContext contexto) {
    return Semantics(
      label: 'Logo de SplitPay',
      child: CustomPaint(
        size: Size.square(tamano),
        painter: _PintorLogo(colorSuperior, colorInferior),
      ),
    );
  }
}

class _PintorLogo extends CustomPainter {
  final Color superior;
  final Color inferior;

  _PintorLogo(this.superior, this.inferior);

  @override
  void paint(Canvas lienzo, Size tamano) {
    // El diseño original mide 256 x 256; escalamos todo al tamaño pedido.
    final escala = tamano.width / 256;
    final radio = 86 * escala;
    final centro = Offset(128 * escala, 128 * escala);
    final separacion = Offset(6 * escala, -18 * escala);

    // Mitad de arriba: empieza arriba a la derecha (-45°) y gira 180° hacia la izquierda.
    _dibujarMitad(lienzo, centro + separacion, radio, -math.pi / 4, superior);
    // Mitad de abajo: empieza abajo a la izquierda (135°) y gira 180° hacia la derecha.
    _dibujarMitad(
      lienzo,
      centro - separacion,
      radio,
      3 * math.pi / 4,
      inferior,
    );
  }

  void _dibujarMitad(
    Canvas lienzo,
    Offset centro,
    double radio,
    double anguloInicio,
    Color color,
  ) {
    final rectangulo = Rect.fromCircle(center: centro, radius: radio);
    final pintura = Paint()
      ..color = color
      ..isAntiAlias = true;
    lienzo.drawArc(rectangulo, anguloInicio, -math.pi, true, pintura);
  }

  @override
  bool shouldRepaint(covariant _PintorLogo anterior) {
    return anterior.superior != superior || anterior.inferior != inferior;
  }
}
