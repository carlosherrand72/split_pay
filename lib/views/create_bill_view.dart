import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/bill_controller.dart';
import '../models/debtor_model.dart';

class VistaCrearCuenta extends StatefulWidget {
  const VistaCrearCuenta({super.key});

  @override
  State<VistaCrearCuenta> createState() => _EstadoVistaCrearCuenta();
}

class _EstadoVistaCrearCuenta extends State<VistaCrearCuenta> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorTitulo = TextEditingController();
  final _controladorMontoPorPersona = TextEditingController();
  final _controladorCantidadPersonas = TextEditingController();
  final _controladorCuentas = ControladorCuentas();

  bool _dividirEnPartesIguales = false;
  bool _guardando = false;

  // Lista dinámica de participantes
  final List<Map<String, TextEditingController>> _participantes = [];

  @override
  void initState() {
    super.initState();
    // Agregar un participante inicial
    _agregarParticipante();
  }

  @override
  void dispose() {
    _controladorTitulo.dispose();
    _controladorMontoPorPersona.dispose();
    _controladorCantidadPersonas.dispose();
    for (final p in _participantes) {
      p['nombre']!.dispose();
      p['monto']!.dispose();
    }
    super.dispose();
  }

  void _agregarParticipante() {
    setState(() {
      _participantes.add({
        'nombre': TextEditingController(),
        'monto': TextEditingController(),
      });
    });
  }

  void _eliminarParticipante(int indice) {
    if (_participantes.length > 1) {
      setState(() {
        _participantes[indice]['nombre']!.dispose();
        _participantes[indice]['monto']!.dispose();
        _participantes.removeAt(indice);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe haber al menos un participante'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  // Validar nombre de participante
  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingresa el nombre';
    }
    return null;
  }

  // Validar monto
  String? _validarMonto(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Ingresa el monto';
    }
    final monto = double.tryParse(valor);
    if (monto == null || monto <= 0) {
      return 'Monto inválido';
    }
    return null;
  }

  // Validar título
  String? _validarTitulo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El título es obligatorio';
    }
    if (valor.trim().length < 3) {
      return 'Mínimo 3 caracteres';
    }
    return null;
  }

  // Guardar cuenta en Firestore
  Future<void> _guardarCuenta() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      List<ModeloDeudor> deudores;
      double montoTotal;

      if (_dividirEnPartesIguales) {
        final montoPorPersona =
            double.parse(_controladorMontoPorPersona.text);
        final cantidad = int.parse(_controladorCantidadPersonas.text);
        montoTotal = montoPorPersona * cantidad;

        deudores = List.generate(
          cantidad,
          (i) => ModeloDeudor(
            identificador: '${DateTime.now().millisecondsSinceEpoch}_$i',
            nombre: 'Persona ${i + 1}',
            monto: montoPorPersona,
          ),
        );
      } else {
        deudores = _participantes.asMap().entries.map((entry) {
          return ModeloDeudor(
            identificador:
                '${DateTime.now().millisecondsSinceEpoch}_${entry.key}',
            nombre: entry.value['nombre']!.text.trim(),
            monto: double.parse(entry.value['monto']!.text),
          );
        }).toList();

        montoTotal = deudores.fold(0.0, (sum, d) => sum + d.monto);
      }

      // Guardar en Firestore y capturar el ID
      final idCuenta = await _controladorCuentas.crearCuenta(
        titulo: _controladorTitulo.text.trim(),
        montoTotal: montoTotal,
        deudores: deudores,
      );

      if (mounted) {
        // Mostrar alerta de éxito
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
            title: const Text('¡Cuenta Creada!'),
            content: Text(
              'La cuenta "${_controladorTitulo.text.trim()}" se guardó '
              'correctamente con ${deudores.length} participante(s) '
              'por un total de RD\$ ${montoTotal.toStringAsFixed(2)}',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, '/qr-carousel',
                      arguments: idCuenta);
                },
                child: const Text('Ver Códigos QR'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: const Text('Volver al Inicio'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        // Mostrar alerta de error
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: const Icon(Icons.error, color: Colors.red, size: 48),
            title: const Text('Error'),
            content: Text('No se pudo guardar la cuenta: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Cuenta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _claveFormulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Campo de título con validación
                  TextFormField(
                    controller: _controladorTitulo,
                    validator: _validarTitulo,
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

                  // Switch para dividir en partes iguales
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SwitchListTile(
                      title: const Text('¿Todos pagan lo mismo?'),
                      subtitle: Text(
                        _dividirEnPartesIguales
                            ? 'Monto idéntico por persona'
                            : 'Montos personalizados por persona',
                      ),
                      value: _dividirEnPartesIguales,
                      onChanged: (valor) {
                        setState(() {
                          _dividirEnPartesIguales = valor;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_dividirEnPartesIguales) ...[
                    TextFormField(
                      controller: _controladorMontoPorPersona,
                      keyboardType: TextInputType.number,
                      validator: _validarMonto,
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
                      controller: _controladorCantidadPersonas,
                      keyboardType: TextInputType.number,
                      validator: (valor) {
                        if (valor == null || valor.isEmpty) {
                          return 'Ingresa la cantidad';
                        }
                        final num = int.tryParse(valor);
                        if (num == null || num < 1) {
                          return 'Mínimo 1 persona';
                        }
                        return null;
                      },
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

                    // Lista dinámica de participantes
                    ...List.generate(_participantes.length, (indice) {
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 8),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Campo nombre
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _participantes[indice]['nombre'],
                                  validator: _validarNombre,
                                  decoration: InputDecoration(
                                    labelText: 'Nombre',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Campo monto
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _participantes[indice]['monto'],
                                  keyboardType: TextInputType.number,
                                  validator: _validarMonto,
                                  decoration: InputDecoration(
                                    labelText: 'RD\$',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              // Botón eliminar
                              IconButton(
                                onPressed: () => _eliminarParticipante(indice),
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Botón agregar participante
                    OutlinedButton.icon(
                      onPressed: _agregarParticipante,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('Agregar otro participante'),
                    ),
                  ],
                  const SizedBox(height: 32),

                  // Botón guardar con estado de carga
                  ElevatedButton(
                    onPressed: _guardando ? null : _guardarCuenta,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TemaAplicacion.colorPrimario,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _guardando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Generar Códigos de Cobro',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
