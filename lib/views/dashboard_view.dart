import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';
import '../widgets/chip_estado.dart';

/// Panel principal (mockup "03 · Dashboard").
class VistaPanel extends StatelessWidget {
  const VistaPanel({super.key});

  @override
  Widget build(BuildContext contexto) {
    final controladorAutenticacion = ControladorAutenticacion();
    final cuentasRecientes = ControladorCuentas().obtenerCuentasRecientes();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                _Encabezado(alCerrarSesion: () => controladorAutenticacion.cerrarSesion(contexto)),
                const SizedBox(height: 24),
                const _TarjetaSaldo(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Text(
                      'Cuentas recientes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                    const Spacer(),
                    TextButton(onPressed: () {}, child: const Text('Ver todas')),
                  ],
                ),
                const SizedBox(height: 4),
                for (final cuenta in cuentasRecientes) ...[
                  _TarjetaCuenta(cuenta: cuenta),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Hola de nuevo, Carlos" + botón de cerrar sesión.
class _Encabezado extends StatelessWidget {
  final VoidCallback alCerrarSesion;

  const _Encabezado({required this.alCerrarSesion});

  @override
  Widget build(BuildContext contexto) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: TemaAplicacion.colorAzulSuave,
          child: Text(
            'C',
            style: TextStyle(fontWeight: FontWeight.w700, color: TemaAplicacion.colorPrimario),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola de nuevo,',
                style: TextStyle(fontSize: 13, color: TemaAplicacion.colorTextoSecundario),
              ),
              Text(
                'Carlos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: TemaAplicacion.colorTextoPrimario,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: TemaAplicacion.colorSuperficie,
            borderRadius: TemaAplicacion.bordeRedondeado,
            border: Border.all(color: TemaAplicacion.colorBorde),
          ),
          child: IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout, color: TemaAplicacion.colorTextoPrimario),
            onPressed: alCerrarSesion,
          ),
        ),
      ],
    );
  }
}

/// Tarjeta azul marino con el saldo simulado y los dos botones principales.
class _TarjetaSaldo extends StatelessWidget {
  const _TarjetaSaldo();

  @override
  Widget build(BuildContext contexto) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: TemaAplicacion.colorMarino,
        child: Stack(
          children: [
            // Círculo decorativo de la esquina
            Positioned(
              right: -60,
              top: -60,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TemaAplicacion.colorPrimario.withValues(alpha: 0.35),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Saldo simulado disponible',
                          style: TextStyle(fontSize: 13, color: Color(0xFFA9B6CF)),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: TemaAplicacion.colorPrimarioClaro,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Simulado',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: TemaAplicacion.colorMarino,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'RD\$ 5,450.00',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Expanded hace que cada botón ocupe la mitad del ancho:
                  // así no se desbordan en teléfonos pequeños.
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(contexto, '/create-bill'),
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Crear cuenta', style: TextStyle(fontSize: 14)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pushNamed(contexto, '/pay-bill'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.transparent,
                            side: const BorderSide(color: Color(0xFF3B4A6B), width: 1.5),
                          ),
                          icon: const Icon(Icons.qr_code_scanner, size: 18),
                          label: const Text('Escanear QR', style: TextStyle(fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de una cuenta compartida con su progreso y participantes.
class _TarjetaCuenta extends StatelessWidget {
  final ModeloCuenta cuenta;

  const _TarjetaCuenta({required this.cuenta});

  @override
  Widget build(BuildContext contexto) {
    final pagados = cuenta.deudores.where((d) => d.estado == 'Pagado').toList();
    final montoPagado = pagados.fold<double>(0, (suma, d) => suma + d.monto);
    final progreso = cuenta.montoTotal == 0 ? 0.0 : montoPagado / cuenta.montoTotal;

    return Material(
      color: TemaAplicacion.colorSuperficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: TemaAplicacion.colorBorde),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(contexto, '/qr-carousel'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: TemaAplicacion.colorAzulSuave,
                      borderRadius: TemaAplicacion.bordeRedondeado,
                    ),
                    child: const Icon(Icons.restaurant, color: TemaAplicacion.colorPrimario, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cuenta.titulo,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: TemaAplicacion.colorTextoPrimario,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${formatearMonto(cuenta.montoTotal)} · ${cuenta.deudores.length} participantes',
                          style: const TextStyle(fontSize: 13, color: TemaAplicacion.colorTextoSecundario),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: TemaAplicacion.colorTextoSecundario),
                ],
              ),
              const SizedBox(height: 14),

              // Progreso de pagos
              Row(
                children: [
                  Text(
                    '${pagados.length} de ${cuenta.deudores.length} pagado',
                    style: const TextStyle(fontSize: 12, color: TemaAplicacion.colorTextoSecundario),
                  ),
                  const Spacer(),
                  Text(
                    '${formatearMonto(montoPagado, decimales: 0)} de ${formatearMonto(cuenta.montoTotal, decimales: 0)}',
                    style: const TextStyle(fontSize: 12, color: TemaAplicacion.colorTextoSecundario),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progreso,
                  minHeight: 8,
                  backgroundColor: TemaAplicacion.colorBorde,
                  color: TemaAplicacion.colorPrimario,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: TemaAplicacion.colorBorde),
              const SizedBox(height: 4),

              // Participantes
              for (final deudor in cuenta.deudores)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: TemaAplicacion.colorFondo,
                        child: Text(
                          deudor.nombre[0],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: TemaAplicacion.colorPrimario,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          deudor.nombre,
                          style: const TextStyle(fontSize: 14, color: TemaAplicacion.colorTextoPrimario),
                        ),
                      ),
                      Text(
                        formatearMonto(deudor.monto, decimales: 0),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ChipEstado(estado: deudor.estado),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Convierte 1800.0 en "RD$ 1,800.00" (o "RD$ 1,800" con decimales: 0).
String formatearMonto(double monto, {int decimales = 2}) {
  final partes = monto.toStringAsFixed(decimales).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (coincidencia) => ',',
  );
  return decimales == 0 ? 'RD\$ $entero' : 'RD\$ $entero.${partes[1]}';
}
