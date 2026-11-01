import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class VistaCrearCuenta extends StatefulWidget {
  const VistaCrearCuenta({super.key});

  @override
  State<VistaCrearCuenta> createState() => _EstadoVistaCrearCuenta();
}

class _EstadoVistaCrearCuenta extends State<VistaCrearCuenta> {
  bool dividirEnPartesIguales = false;

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Título de la salida (ej. Almuerzo)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: const Text('¿Todos pagan lo mismo?'),
                subtitle: Text(
                  dividirEnPartesIguales
                      ? 'Monto idéntico por persona'
                      : 'Montos personalizados por persona',
                ),
                value: dividirEnPartesIguales,
                onChanged: (valor) {
                  setState(() {
                    dividirEnPartesIguales = valor;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            if (dividirEnPartesIguales) ...[
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monto por persona (RD\$)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Cantidad de personas esperadas',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ] else ...[
              const Text(
                'Deudores y Montos Exactos',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              _construirFilaParticipante('Juan', 'RD\$ 350.00'),
              _construirFilaParticipante('Pedro', 'RD\$ 600.00'),
              _construirFilaParticipante('Lucas', 'RD\$ 850.00'),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Agregar otro participante'),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(contexto, '/qr-carousel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: TemaAplicacion.colorPrimario,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Generar Códigos de Cobro',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirFilaParticipante(String nombre, String monto) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(child: Text(nombre[0])),
        title: Text(nombre),
        trailing: Text(
          monto,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}
