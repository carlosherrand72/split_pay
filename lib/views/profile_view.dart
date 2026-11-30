import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../models/user_model.dart';
import '../widgets/dialogo_recuperar.dart';
import 'dashboard_view.dart' show formatearMonto;

/// Pantalla de Perfil y Ajustes.
class VistaPerfil extends StatefulWidget {
  const VistaPerfil({super.key});

  @override
  State<VistaPerfil> createState() => _EstadoVistaPerfil();
}

class _EstadoVistaPerfil extends State<VistaPerfil> {
  final _controladorPerfil = ControladorPerfil();
  final _controladorAuth = ControladorAutenticacion();

  // El stream se crea UNA vez aquí y no dentro de build():
  // así no abrimos una conexión nueva cada vez que la pantalla se redibuja.
  late final Stream<ModeloUsuario?> _perfil = _controladorPerfil
      .escucharPerfil();

  static const _meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  String _formatearFecha(DateTime? fecha) {
    if (fecha == null) return '—';
    return '${_meses[fecha.month - 1]} ${fecha.year}';
  }

  Future<void> _editarNombre(String nombreActual) async {
    final guardado = await showDialog<bool>(
      context: context,
      builder: (_) => _DialogoEditarNombre(
        nombreActual: nombreActual,
        controlador: _controladorPerfil,
      ),
    );
    if (guardado == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre actualizado'),
          backgroundColor: TemaAplicacion.colorPagado,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext contexto) {
    final correo = _controladorPerfil.correoActual();
    final soloGoogle = _controladorPerfil.entroSoloConGoogle();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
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
                    Text(
                      'Mi perfil',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: TemaAplicacion.colorTextoPrimario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                StreamBuilder<ModeloUsuario?>(
                  stream: _perfil,
                  builder: (contexto, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError) {
                      return _tarjeta(
                        child: Text(
                          'No se pudo cargar tu perfil. Revisa tu conexión.',
                          style: TextStyle(
                            color: TemaAplicacion.colorPendienteTexto,
                          ),
                        ),
                      );
                    }

                    final usuario = snapshot.data;
                    final nombre = (usuario?.nombre.isNotEmpty ?? false)
                        ? usuario!.nombre
                        : 'Usuario';

                    return Column(
                      children: [
                        _tarjetaUsuario(nombre, correo, soloGoogle),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _dato(
                                'Saldo simulado',
                                formatearMonto(usuario?.saldoSimulado ?? 0),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _dato(
                                'Miembro desde',
                                _formatearFecha(usuario?.fechaRegistro),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                _tituloSeccion('Ajustes'),
                _tarjeta(
                  relleno: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: TemaAplicacion.modo,
                        builder: (contexto, modo, _) => SwitchListTile(
                          secondary: Icon(
                            Icons.dark_mode_outlined,
                            color: TemaAplicacion.colorTextoSecundario,
                          ),
                          title: _textoOpcion('Modo oscuro'),
                          value: modo == ThemeMode.dark,
                          onChanged: (_) => TemaAplicacion.alternarModo(),
                        ),
                      ),
                      if (!soloGoogle) ...[
                        _separador(),
                        _opcion(
                          icono: Icons.lock_reset,
                          titulo: 'Cambiar contraseña',
                          subtitulo: 'Te enviamos un enlace a tu correo',
                          alTocar: () => DialogoRecuperarContrasena.mostrar(
                            contexto,
                            correoInicial: correo,
                            correoEditable: false,
                          ),
                        ),
                      ],
                      _separador(),
                      _opcion(
                        icono: Icons.swap_vert_rounded,
                        titulo: 'Movimientos',
                        alTocar: () =>
                            Navigator.pushNamed(contexto, '/movements'),
                      ),
                      _separador(),
                      _opcion(
                        icono: Icons.history,
                        titulo: 'Historial de cuentas',
                        alTocar: () =>
                            Navigator.pushNamed(contexto, '/history'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _tituloSeccion('Acerca de'),
                _tarjeta(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: TemaAplicacion.colorTextoSecundario,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'SplitPay 1.0 · Proyecto de Desarrollo de '
                          'Aplicaciones Móviles (PUCMM).\n'
                          'El saldo es simulado: no se mueve dinero real.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: TemaAplicacion.colorTextoSecundario,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                OutlinedButton.icon(
                  onPressed: () => _controladorAuth.cerrarSesion(contexto),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFDC2626)),
                    shape: RoundedRectangleBorder(
                      borderRadius: TemaAplicacion.bordeRedondeado,
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaUsuario(String nombre, String correo, bool soloGoogle) {
    return _tarjeta(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: TemaAplicacion.colorAzulSuave,
            child: Text(
              nombre[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: TemaAplicacion.colorPrimario,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: TemaAplicacion.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  correo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: TemaAplicacion.colorTextoSecundario,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: TemaAplicacion.colorAzulSuave,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    soloGoogle ? 'Cuenta de Google' : 'Correo verificado',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: TemaAplicacion.colorPrimario,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Editar nombre',
            icon: Icon(
              Icons.edit_outlined,
              color: TemaAplicacion.colorTextoSecundario,
            ),
            onPressed: () => _editarNombre(nombre),
          ),
        ],
      ),
    );
  }

  Widget _dato(String titulo, String valor) {
    return _tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              color: TemaAplicacion.colorTextoSecundario,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: TemaAplicacion.colorTextoPrimario,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjeta({
    required Widget child,
    EdgeInsets relleno = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: relleno,
      decoration: BoxDecoration(
        color: TemaAplicacion.colorSuperficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaAplicacion.colorBorde),
      ),
      child: child,
    );
  }

  Widget _tituloSeccion(String texto) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: TemaAplicacion.colorTextoPrimario,
        ),
      ),
    );
  }

  Widget _textoOpcion(String texto) {
    return Text(
      texto,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: TemaAplicacion.colorTextoPrimario,
      ),
    );
  }

  Widget _opcion({
    required IconData icono,
    required String titulo,
    String? subtitulo,
    required VoidCallback alTocar,
  }) {
    return ListTile(
      leading: Icon(icono, color: TemaAplicacion.colorTextoSecundario),
      title: _textoOpcion(titulo),
      subtitle: subtitulo == null
          ? null
          : Text(
              subtitulo,
              style: TextStyle(
                fontSize: 12,
                color: TemaAplicacion.colorTextoSecundario,
              ),
            ),
      trailing: Icon(
        Icons.chevron_right,
        color: TemaAplicacion.colorTextoSecundario,
      ),
      onTap: alTocar,
    );
  }

  Widget _separador() => Divider(height: 1, color: TemaAplicacion.colorBorde);
}

/// Diálogo para cambiar el nombre. Devuelve true si se guardó.
class _DialogoEditarNombre extends StatefulWidget {
  final String nombreActual;
  final ControladorPerfil controlador;

  const _DialogoEditarNombre({
    required this.nombreActual,
    required this.controlador,
  });

  @override
  State<_DialogoEditarNombre> createState() => _EstadoDialogoEditarNombre();
}

class _EstadoDialogoEditarNombre extends State<_DialogoEditarNombre> {
  final _claveFormulario = GlobalKey<FormState>();
  late final TextEditingController _controladorNombre = TextEditingController(
    text: widget.nombreActual,
  );
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_claveFormulario.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _error = null;
    });

    final error = await widget.controlador.cambiarNombre(
      _controladorNombre.text,
    );

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _guardando = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext contexto) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Editar nombre'),
      content: Form(
        key: _claveFormulario,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _controladorNombre,
              enabled: !_guardando,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              validator: widget.controlador.validarNombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFFDC2626))),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.pop(contexto, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _guardando ? null : _guardar,
          child: _guardando
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
