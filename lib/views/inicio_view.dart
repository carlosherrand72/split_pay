import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../widgets/logo_splitpay.dart';

/// Pantalla de bienvenida.
class VistaInicio extends StatelessWidget {
  const VistaInicio({super.key});

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      backgroundColor: TemaAplicacion.colorMarino,
      body: Stack(
        children: [
          Positioned(
            right: -120,
            top: 80,
            child: _circuloDecorativo(340, TemaAplicacion.colorPrimario, 0.18),
          ),
          Positioned(
            left: -90,
            bottom: 140,
            child: _circuloDecorativo(
              220,
              TemaAplicacion.colorPrimarioClaro,
              0.14,
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            LogoSplitPay(tamano: 88),
                            SizedBox(height: 20),
                            Text(
                              'SplitPay',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Divide cuentas al instante con un código QR',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: Color(0xFFC9D3E6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            Navigator.pushReplacementNamed(contexto, '/login'),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Comenzar'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Desarrollo Móvil · PUCMM',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA9B6CF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circuloDecorativo(double tamano, Color color, double opacidad) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacidad),
      ),
    );
  }
}
