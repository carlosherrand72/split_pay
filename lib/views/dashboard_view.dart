import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';
import '../services/firebase_service.dart';

class VistaPanel extends StatefulWidget {
  const VistaPanel({super.key});

  @override
  State<VistaPanel> createState() => _EstadoVistaPanel();
}

class _EstadoVistaPanel extends State<VistaPanel> {
  final _controladorAuth = ControladorAutenticacion();
  final _controladorCuentas = ControladorCuentas();
  final _servicio = ServicioFirebase();
  String _nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
  }

  void _cargarNombreUsuario() async {
    final nombre = await _servicio.obtenerNombreUsuario();
    if (mounted && nombre != null) {
      setState(() => _nombreUsuario = nombre);
    }
  }

  // Confirmar eliminación de cuenta
  void _confirmarEliminacion(BuildContext contexto, ModeloCuenta cuenta) {
    showDialog(
      context: contexto,
      builder: (ctx) => AlertDialog(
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
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Billetera'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial',
            onPressed: () => Navigator.pushNamed(contexto, '/history'),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.pushNamed(contexto, '/pay-bill'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _controladorAuth.cerrarSesion(contexto),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tarjeta de bienvenida con saldo
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        TemaAplicacion.colorPrimario,
                        TemaAplicacion.colorPrimarioClaro,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, $_nombreUsuario',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Saldo Simulado Disponible',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'RD\$ 5,450.00',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () =>
                                Navigator.pushNamed(contexto, '/create-bill'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: TemaAplicacion.colorPrimario,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Crear Cuenta'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () =>
                                Navigator.pushNamed(contexto, '/pay-bill'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white70),
                              backgroundColor: Colors.white.withOpacity(0.15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Escanear QR'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Cuentas y Salidas Recientes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 12),

                // Lista en tiempo real desde Firestore
                StreamBuilder<List<ModeloCuenta>>(
                  stream: _controladorCuentas.obtenerCuentasStream(),
                  builder: (contexto, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 8),
                              Text(
                                'Error al cargar cuentas:\n${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final cuentas = snapshot.data ?? [];

                    if (cuentas.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text(
                                'No hay cuentas aún.\nCrea tu primera cuenta.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cuentas.length,
                      itemBuilder: (contexto, indice) {
                        final cuenta = cuentas[indice];
                        final pagados = cuenta.deudores
                            .where((d) => d.estado == 'Pagado')
                            .length;

                        return Dismissible(
                          key: Key(cuenta.identificador),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (direction) async {
                            _confirmarEliminacion(contexto, cuenta);
                            return false;
                          },
                          child: Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFDEEBFF),
                                child: Icon(
                                  Icons.restaurant,
                                  color: TemaAplicacion.colorPrimario,
                                ),
                              ),
                              title: Text(cuenta.titulo),
                              subtitle: Text(
                                'Total: RD\$ ${cuenta.montoTotal.toStringAsFixed(2)} '
                                '• $pagados/${cuenta.deudores.length} pagados',
                              ),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () => Navigator.pushNamed(
                                  contexto, '/qr-carousel',
                                  arguments: cuenta.identificador),
                            ),
                          ),
                        );
                      },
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
}
