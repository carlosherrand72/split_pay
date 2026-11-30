import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';
import '../services/firebase_service.dart';
import '../widgets/boton_tema.dart';
import '../widgets/chip_estado.dart';
import '../widgets/hoja_recarga.dart';

/// Pantalla principal: saldo, accesos rápidos y las cuentas del usuario en tiempo real.
class VistaPanel extends StatefulWidget {
  const VistaPanel({super.key});

  @override
  State<VistaPanel> createState() => _EstadoVistaPanel();
}

class _EstadoVistaPanel extends State<VistaPanel> {
  final _controladorCuentas = ControladorCuentas();
  final _servicio = ServicioFirebase();
  String _nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
    _servicio.completarNombreEnMisCuentas();
  }

  Widget _botonTarjeta({
    required IconData icono,
    required String texto,
    required VoidCallback alTocar,
  }) {
    return OutlinedButton.icon(
      onPressed: alTocar,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        side: const BorderSide(color: Color(0xFF3B4A6B), width: 1.5),
      ),
      icon: Icon(icono, size: 18),
      label: Text(texto, style: const TextStyle(fontSize: 13)),
    );
  }

  void _cargarNombreUsuario() async {
    final nombre = await _servicio.obtenerNombreUsuario();
    if (mounted && nombre != null) {
      setState(() => _nombreUsuario = nombre);
    }
  }

  /// Abre el Perfil y, al volver, recarga el nombre por si lo cambió.
  Future<void> _abrirPerfil(BuildContext contexto) async {
    await Navigator.pushNamed(contexto, '/profile');
    _cargarNombreUsuario();
  }

  void _confirmarEliminacion(BuildContext contexto, ModeloCuenta cuenta) {
    showDialog(
      context: contexto,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar Cuenta'),
        content: Text(
          '¿Estás seguro de eliminar "${cuenta.titulo}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _controladorCuentas.eliminarCuenta(cuenta.identificador);
              if (contexto.mounted) {
                ScaffoldMessenger.of(contexto).showSnackBar(
                  SnackBar(
                    content: Text('Cuenta "${cuenta.titulo}" eliminada'),
                    backgroundColor: TemaAplicacion.colorPendiente,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                _buildEncabezado(contexto),
                const SizedBox(height: 24),

                _buildTarjetaSaldo(contexto),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Text(
                      'Cuentas recientes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(contexto).colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(contexto, '/history'),
                      child: const Text('Ver todas'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                StreamBuilder<List<ModeloCuenta>>(
                  stream: _controladorCuentas.obtenerCuentasStream(),
                  builder: (contexto, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: TemaAplicacion.colorPendienteTexto,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Error al cargar cuentas:\n${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: TemaAplicacion.colorPendienteTexto,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final cuentas = (snapshot.data ?? [])
                        .where(
                          (cuenta) =>
                              cuenta.deudores.any((d) => d.estado != 'Pagado'),
                        )
                        .toList();

                    if (cuentas.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 48,
                                color: TemaAplicacion.colorTextoSecundario,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No hay cuentas pendientes de pago.\n'
                                'Las cuentas pagadas están en el historial.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: TemaAplicacion.colorTextoSecundario,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (int i = 0; i < cuentas.length; i++) ...[
                          _buildTarjetaCuenta(contexto, cuentas[i]),
                          if (i < cuentas.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEncabezado(BuildContext contexto) {
    final colorTexto = Theme.of(contexto).colorScheme.onSurface;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: TemaAplicacion.bordeRedondeado,
            onTap: () => _abrirPerfil(contexto),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: TemaAplicacion.colorAzulSuave,
                  child: Text(
                    _nombreUsuario.isNotEmpty
                        ? _nombreUsuario[0].toUpperCase()
                        : 'U',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: TemaAplicacion.colorTextoPrimario,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola de nuevo,',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colorTexto,
                        ),
                      ),
                      Text(
                        _nombreUsuario,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colorTexto,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: TemaAplicacion.colorTextoSecundario,
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: TemaAplicacion.colorSuperficie,
            borderRadius: TemaAplicacion.bordeRedondeado,
            border: Border.all(color: TemaAplicacion.colorBorde),
          ),
          child: const BotonTema(),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: TemaAplicacion.colorSuperficie,
            borderRadius: TemaAplicacion.bordeRedondeado,
            border: Border.all(color: TemaAplicacion.colorBorde),
          ),
          child: IconButton(
            tooltip: 'Historial',
            icon: Icon(Icons.history, color: TemaAplicacion.colorTextoPrimario),
            onPressed: () => Navigator.pushNamed(contexto, '/history'),
          ),
        ),
      ],
    );
  }

  Widget _buildTarjetaSaldo(BuildContext contexto) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: TemaAplicacion.colorMarino,
        child: Stack(
          children: [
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
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFFA9B6CF),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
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
                  StreamBuilder<double>(
                    stream: _servicio.escucharSaldo(),
                    builder: (contexto, snapshot) {
                      final saldo = snapshot.data;
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          saldo == null ? 'RD\$ ...' : formatearMonto(saldo),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _botonTarjeta(
                        icono: Icons.add_card_rounded,
                        texto: 'Recargar',
                        alTocar: () => HojaRecarga.mostrar(contexto),
                      ),
                      const SizedBox(width: 8),
                      _botonTarjeta(
                        icono: Icons.receipt_long_rounded,
                        texto: 'Movimientos',
                        alTocar: () =>
                            Navigator.pushNamed(contexto, '/movements'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(contexto, '/create-bill'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text(
                            'Crear cuenta',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(contexto, '/scan'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.transparent,
                            side: const BorderSide(
                              color: Color(0xFF3B4A6B),
                              width: 1.5,
                            ),
                          ),
                          icon: const Icon(Icons.qr_code_scanner, size: 18),
                          label: const Text(
                            'Escanear QR',
                            style: TextStyle(fontSize: 14),
                          ),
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

  /// Tarjeta de una cuenta; se desliza hacia un lado para eliminarla.
  Widget _buildTarjetaCuenta(BuildContext contexto, ModeloCuenta cuenta) {
    final colorTexto = Theme.of(contexto).colorScheme.onSurface;
    final pagados = cuenta.deudores.where((d) => d.estaPagado).toList();
    // Incluye los abonos parciales
    final montoPagado = cuenta.deudores.fold<double>(
      0,
      (suma, d) => suma + d.montoPagado,
    );
    final progreso = cuenta.montoTotal == 0
        ? 0.0
        : montoPagado / cuenta.montoTotal;

    return Dismissible(
      key: Key(cuenta.identificador),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFDC2626),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        _confirmarEliminacion(contexto, cuenta);
        return false;
      },
      child: Material(
        color: TemaAplicacion.colorSuperficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: TemaAplicacion.colorBorde),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => Navigator.pushNamed(
                contexto,
                '/qr-carousel',
                arguments: cuenta.identificador,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
                          child: const Icon(
                            Icons.restaurant,
                            color: TemaAplicacion.colorPrimario,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cuenta.titulo,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: TemaAplicacion.colorTextoPrimario,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${formatearMonto(cuenta.montoTotal)} · ${cuenta.deudores.length} participantes',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: TemaAplicacion.colorTextoSecundario,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: TemaAplicacion.colorTextoSecundario,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '${pagados.length} de ${cuenta.deudores.length} pagado',
                          style: TextStyle(
                            fontSize: 12,
                            color: TemaAplicacion.colorTextoSecundario,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${formatearMonto(montoPagado, decimales: 0)} de ${formatearMonto(cuenta.montoTotal, decimales: 0)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: TemaAplicacion.colorTextoSecundario,
                          ),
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
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: TemaAplicacion.colorBorde),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              title: Text(
                'Deudores (${cuenta.deudores.length})',
                style: TextStyle(
                  color: colorTexto,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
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
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: TemaAplicacion.colorTextoPrimario,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                deudor.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: TemaAplicacion.colorTextoPrimario,
                                ),
                              ),
                              if (deudor.estado == 'Parcial')
                                Text(
                                  'Faltan ${formatearMonto(deudor.restante)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: TemaAplicacion.colorTextoSecundario,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          formatearMonto(deudor.monto, decimales: 0),
                          style: TextStyle(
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
          ],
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
