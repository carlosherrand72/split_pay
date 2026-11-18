import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class BotonTema extends StatelessWidget {
  final Color? color;

  const BotonTema({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: TemaAplicacion.modo,
      builder: (context, modo, _) {
        final modoOscuro = modo == ThemeMode.dark;
        return IconButton(
          tooltip: modoOscuro ? 'Activar modo claro' : 'Activar modo oscuro',
          color: color,
          icon: Icon(
            modoOscuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () async {
            try {
              await TemaAplicacion.alternarModo();
            } on Exception catch (error) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No se pudo guardar el tema: $error')),
                );
              }
            }
          },
        );
      },
    );
  }
}
