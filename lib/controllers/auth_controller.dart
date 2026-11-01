import 'package:flutter/material.dart';

class ControladorAutenticacion {
  void iniciarSesionConCorreo(
    BuildContext contexto,
    String correo,
    String contrasena,
  ) {
    Navigator.pushReplacementNamed(contexto, '/dashboard');
  }

  void iniciarSesionConGoogle(BuildContext contexto) {
    // Login con Google
    Navigator.pushReplacementNamed(contexto, '/dashboard');
  }

  void cerrarSesion(BuildContext contexto) {
    Navigator.pushReplacementNamed(contexto, '/login');
  }
}
