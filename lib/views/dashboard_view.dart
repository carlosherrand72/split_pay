import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/bill_controller.dart';

class VistaPanel extends StatelessWidget {
  const VistaPanel({super.key});

  @override
  Widget build(BuildContext contexto) {
    final controladorAutenticacion = ControladorAutenticacion();
    final controladorCuentas = ControladorCuentas();
    final cuentasRecientes = controladorCuentas.obtenerCuentasRecientes();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Billetera'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => Navigator.pushNamed(contexto, '/pay-bill'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => controladorAutenticacion.cerrarSesion(contexto),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                  const Text(
                    'Saldo Simulado Disponible',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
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
                          // ✅ Correcto:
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
                          side: const BorderSide(color: Colors.white),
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
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cuentasRecientes.length,
              itemBuilder: (contexto, indice) {
                final cuenta = cuentasRecientes[indice];
                return Card(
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
                      'Total: RD\$ ${cuenta.montoTotal.toStringAsFixed(2)} • ${cuenta.deudores.length} participantes',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.pushNamed(contexto, '/qr-carousel'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
