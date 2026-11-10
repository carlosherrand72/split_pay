import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../models/bill_model.dart';

class VistaHistorial extends StatelessWidget {
  const VistaHistorial({super.key});

  @override
  Widget build(BuildContext contexto) {
    final controladorCuentas = ControladorCuentas();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Cuentas'),
      ),
      body: StreamBuilder<List<ModeloCuenta>>(
        stream: controladorCuentas.obtenerCuentasStream(),
        builder: (contexto, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }

          final cuentas = snapshot.data ?? [];

          if (cuentas.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay registros aún',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resumen general
                Card(
                  elevation: 0,
                  color: const Color(0xFFDEEBFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _construirEstadistica(
                          'Total Cuentas',
                          '${cuentas.length}',
                          Icons.receipt_long,
                        ),
                        _construirEstadistica(
                          'Monto Total',
                          'RD\$ ${cuentas.fold<double>(0, (s, c) => s + c.montoTotal).toStringAsFixed(0)}',
                          Icons.attach_money,
                        ),
                        _construirEstadistica(
                          'Participantes',
                          '${cuentas.fold<int>(0, (s, c) => s + c.deudores.length)}',
                          Icons.people,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Tabla de datos almacenados
                const Text(
                  'Detalle de Registros',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 12),

                // Tabla con DataTable
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        TemaAplicacion.colorPrimario.withOpacity(0.1),
                      ),
                      columns: const [
                        DataColumn(
                          label: Text('Título',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('Monto Total',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          numeric: true,
                        ),
                        DataColumn(
                          label: Text('Participantes',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          numeric: true,
                        ),
                        DataColumn(
                          label: Text('Pagados',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          numeric: true,
                        ),
                        DataColumn(
                          label: Text('Fecha',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        DataColumn(
                          label: Text('Acciones',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                      rows: cuentas.map((cuenta) {
                        final pagados = cuenta.deudores
                            .where((d) => d.estado == 'Pagado')
                            .length;
                        final fecha =
                            '${cuenta.fechaCreacion.day}/${cuenta.fechaCreacion.month}/${cuenta.fechaCreacion.year}';

                        return DataRow(cells: [
                          DataCell(Text(cuenta.titulo)),
                          DataCell(Text(
                            'RD\$ ${cuenta.montoTotal.toStringAsFixed(2)}',
                          )),
                          DataCell(Text('${cuenta.deudores.length}')),
                          DataCell(
                            Text(
                              '$pagados/${cuenta.deudores.length}',
                              style: TextStyle(
                                color: pagados == cuenta.deudores.length
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(Text(fecha)),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red, size: 20),
                              onPressed: () {
                                _confirmarEliminacion(
                                    contexto, cuenta, controladorCuentas);
                              },
                            ),
                          ),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Lista expandible con detalles de deudores
                const Text(
                  'Detalles por Cuenta',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 12),

                ...cuentas.map((cuenta) => Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFDEEBFF),
                          child: Icon(Icons.restaurant,
                              color: TemaAplicacion.colorPrimario),
                        ),
                        title: Text(cuenta.titulo),
                        subtitle: Text(
                          'RD\$ ${cuenta.montoTotal.toStringAsFixed(2)}',
                        ),
                        children: cuenta.deudores.map((deudor) {
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              child: Text(deudor.nombre[0]),
                            ),
                            title: Text(deudor.nombre),
                            subtitle: Text(
                              'RD\$ ${deudor.monto.toStringAsFixed(2)}',
                            ),
                            trailing: Chip(
                              label: Text(
                                deudor.estado,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: deudor.estado == 'Pagado'
                                      ? Colors.green.shade800
                                      : Colors.orange.shade800,
                                ),
                              ),
                              backgroundColor: deudor.estado == 'Pagado'
                                  ? Colors.green.shade100
                                  : Colors.orange.shade100,
                            ),
                          );
                        }).toList(),
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _construirEstadistica(String etiqueta, String valor, IconData icono) {
    return Column(
      children: [
        Icon(icono, color: TemaAplicacion.colorPrimario),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          etiqueta,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  void _confirmarEliminacion(
    BuildContext contexto,
    ModeloCuenta cuenta,
    ControladorCuentas controlador,
  ) {
    showDialog(
      context: contexto,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Registro'),
        content: Text('¿Eliminar "${cuenta.titulo}" del historial?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await controlador.eliminarCuenta(cuenta.identificador);
              if (contexto.mounted) {
                ScaffoldMessenger.of(contexto).showSnackBar(
                  const SnackBar(
                    content: Text('Registro eliminado'),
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
}
