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

  final List<Map<String, TextEditingController>> _participantes = [];

  final List<TextEditingController> _nombresIguales = [];
  static const int _maximoPersonas = 30;

  void _ajustarNombresIguales(String texto) {
    final cantidad = int.tryParse(texto) ?? 0;
    if (cantidad < 0 || cantidad > _maximoPersonas) return;
    setState(() {
      while (_nombresIguales.length < cantidad) {
        _nombresIguales.add(TextEditingController());
      }
      while (_nombresIguales.length > cantidad) {
        _nombresIguales.removeLast().dispose();
      }
    });
  }

  @override
  void initState() {
    super.initState();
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
    for (final c in _nombresIguales) {
      c.dispose();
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
        SnackBar(
          content: const Text('Debe haber al menos un participante'),
          backgroundColor: TemaAplicacion.colorPendiente,
        ),
      );
    }
  }

  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Ingresa el nombre';
    return null;
  }

  String? _validarMonto(String? valor) {
    if (valor == null || valor.isEmpty) return 'Ingresa el monto';
    final monto = double.tryParse(valor);
    if (monto == null || monto <= 0) return 'Monto inválido';
    return null;
  }

  String? _validarTitulo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El título es obligatorio';
    }
    if (valor.trim().length < 3) return 'Mínimo 3 caracteres';
    return null;
  }

  Future<void> _guardarCuenta() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      List<ModeloDeudor> deudores;
      double montoTotal;

      if (_dividirEnPartesIguales) {
        final montoPorPersona = double.parse(_controladorMontoPorPersona.text);
        final cantidad = int.parse(_controladorCantidadPersonas.text);
        montoTotal = montoPorPersona * cantidad;

        deudores = List.generate(cantidad, (i) {
          // Si no escribió el nombre, ponemos "Persona N" y lo marcamos
          // como genérico: se cambiará por el nombre real al pagar.
          final escrito = i < _nombresIguales.length
              ? _nombresIguales[i].text.trim()
              : '';
          return ModeloDeudor(
            identificador: '${DateTime.now().millisecondsSinceEpoch}_$i',
            nombre: escrito.isEmpty ? 'Persona ${i + 1}' : escrito,
            nombreGenerico: escrito.isEmpty,
            monto: montoPorPersona,
          );
        });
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

      final idCuenta = await _controladorCuentas.crearCuenta(
        titulo: _controladorTitulo.text.trim(),
        montoTotal: montoTotal,
        deudores: deudores,
      );

      if (mounted) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: Icon(
              Icons.check_circle,
              color: TemaAplicacion.colorPagado,
              size: 48,
            ),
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
                  Navigator.pushNamed(
                    context,
                    '/qr-carousel',
                    arguments: idCuenta,
                  );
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
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(Icons.error, color: Color(0xFFDC2626), size: 48),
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
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: TemaAplicacion.colorSuperficie,
                        borderRadius: TemaAplicacion.bordeRedondeado,
                        border: Border.all(color: TemaAplicacion.colorBorde),
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                        onPressed: () => Navigator.pop(contexto),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Nueva Cuenta',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: TemaAplicacion.colorTextoPrimario,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Form(
                  key: _claveFormulario,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _controladorTitulo,
                        validator: _validarTitulo,
                        decoration: const InputDecoration(
                          labelText: 'Título de la salida (ej. Almuerzo)',
                        ),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        decoration: BoxDecoration(
                          color: TemaAplicacion.colorSuperficie,
                          borderRadius: TemaAplicacion.bordeRedondeado,
                          border: Border.all(color: TemaAplicacion.colorBorde),
                        ),
                        child: SwitchListTile(
                          title: const Text('¿Todos pagan lo mismo?'),
                          subtitle: Text(
                            _dividirEnPartesIguales
                                ? 'Monto idéntico por persona'
                                : 'Montos personalizados por persona',
                            style: TextStyle(
                              color: TemaAplicacion.colorTextoSecundario,
                            ),
                          ),
                          value: _dividirEnPartesIguales,
                          onChanged: (valor) =>
                              setState(() => _dividirEnPartesIguales = valor),
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_dividirEnPartesIguales) ...[
                        TextFormField(
                          controller: _controladorMontoPorPersona,
                          keyboardType: TextInputType.number,
                          validator: _validarMonto,
                          decoration: const InputDecoration(
                            labelText: 'Monto por persona (RD\$)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _controladorCantidadPersonas,
                          keyboardType: TextInputType.number,
                          onChanged: _ajustarNombresIguales,
                          validator: (valor) {
                            if (valor == null || valor.isEmpty) {
                              return 'Ingresa la cantidad';
                            }
                            final num = int.tryParse(valor);
                            if (num == null || num < 1) {
                              return 'Mínimo 1 persona';
                            }
                            if (num > _maximoPersonas) {
                              return 'Máximo $_maximoPersonas personas';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            labelText: 'Cantidad de personas esperadas',
                          ),
                        ),
                        if (_nombresIguales.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Nombres (opcional)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: TemaAplicacion.colorTextoPrimario,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Si lo dejas vacío, se llenará solo con el '
                            'nombre de quien pague.',
                            style: TextStyle(
                              fontSize: 12,
                              color: TemaAplicacion.colorTextoSecundario,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < _nombresIguales.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: TextFormField(
                                controller: _nombresIguales[i],
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  hintText: 'Persona ${i + 1}',
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                              ),
                            ),
                        ],
                      ] else ...[
                        Text(
                          'Deudores y Montos Exactos',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: TemaAplicacion.colorTextoPrimario,
                          ),
                        ),
                        const SizedBox(height: 8),

                        ...List.generate(_participantes.length, (indice) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: TemaAplicacion.colorSuperficie,
                              borderRadius: TemaAplicacion.bordeRedondeado,
                              border: Border.all(
                                color: TemaAplicacion.colorBorde,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller:
                                        _participantes[indice]['nombre'],
                                    validator: _validarNombre,
                                    decoration: const InputDecoration(
                                      labelText: 'Nombre',
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _participantes[indice]['monto'],
                                    keyboardType: TextInputType.number,
                                    validator: _validarMonto,
                                    decoration: const InputDecoration(
                                      labelText: 'RD\$',
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _eliminarParticipante(indice),
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        OutlinedButton.icon(
                          onPressed: _agregarParticipante,
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('Agregar otro participante'),
                        ),
                      ],
                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: _guardando ? null : _guardarCuenta,
                        child: _guardando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Generar Códigos de Cobro'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
