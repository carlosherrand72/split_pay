import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

class ControladorAutenticacion {
  final ServicioFirebase _servicio = ServicioFirebase();

  // Validar formato de correo electrónico
  String? validarCorreo(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'El correo es obligatorio';
    }
    final regExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regExp.hasMatch(valor)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  // Validar contraseña
  String? validarContrasena(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (valor.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    return null;
  }

  // =============================================
  // REGISTRO de nuevo usuario (Firebase Auth)
  // =============================================
  Future<bool> registrarUsuario(
    BuildContext contexto,
    String nombre,
    String correo,
    String contrasena,
  ) async {
    try {
      // Crear usuario en Firebase Auth
      final user = await _servicio.registrarConCorreo(correo, contrasena);

      if (user != null) {
        // Actualizar el displayName en Firebase Auth
        await user.updateDisplayName(nombre);

        // Guardar datos del usuario en Firestore
        await _servicio.guardarUsuarioEnFirestore(user.uid, nombre, correo);

        // Guardar datos en SharedPreferences
        await _servicio.guardarSesionActiva(true);
        await _servicio.guardarUltimoCorreo(correo);
        await _servicio.guardarNombreUsuario(nombre);

        if (contexto.mounted) {
          ScaffoldMessenger.of(contexto).showSnackBar(
            const SnackBar(
              content: Text('¡Cuenta creada exitosamente!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      String mensaje;
      switch (e.code) {
        case 'weak-password':
          mensaje = 'La contraseña es muy débil';
          break;
        case 'email-already-in-use':
          mensaje = 'Ya existe una cuenta con ese correo';
          break;
        case 'invalid-email':
          mensaje = 'El correo no es válido';
          break;
        default:
          mensaje = 'Error al crear cuenta: ${e.message}';
      }

      if (contexto.mounted) {
        showDialog(
          context: contexto,
          builder: (ctx) => AlertDialog(
            title: const Text('Error de Registro'),
            content: Text(mensaje),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return false;
    }
  }

  // =============================================
  // INICIAR SESIÓN con correo (Firebase Auth real)
  // =============================================
  Future<void> iniciarSesionConCorreo(
    BuildContext contexto,
    String correo,
    String contrasena,
  ) async {
    try {
      // Autenticar con Firebase Auth
      final user = await _servicio.iniciarSesionConCorreo(correo, contrasena);

      if (user != null) {
        // Obtener nombre del usuario desde Firestore
        final datos = await _servicio.obtenerDatosUsuario(user.uid);
        final nombre = datos?['nombre'] ?? user.displayName ?? correo.split('@').first;

        // Guardar datos en SharedPreferences
        await _servicio.guardarSesionActiva(true);
        await _servicio.guardarUltimoCorreo(correo);
        await _servicio.guardarNombreUsuario(nombre);

        if (contexto.mounted) {
          ScaffoldMessenger.of(contexto).showSnackBar(
            const SnackBar(
              content: Text('¡Inicio de sesión exitoso!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacementNamed(contexto, '/dashboard');
        }
      }
    } on FirebaseAuthException catch (e) {
      String mensaje;
      switch (e.code) {
        case 'user-not-found':
          mensaje = 'No existe una cuenta con ese correo';
          break;
        case 'wrong-password':
          mensaje = 'Contraseña incorrecta';
          break;
        case 'invalid-email':
          mensaje = 'El correo no es válido';
          break;
        case 'user-disabled':
          mensaje = 'Esta cuenta ha sido deshabilitada';
          break;
        case 'invalid-credential':
          mensaje = 'Correo o contraseña incorrectos';
          break;
        default:
          mensaje = 'Error al iniciar sesión: ${e.message}';
      }

      if (contexto.mounted) {
        showDialog(
          context: contexto,
          builder: (ctx) => AlertDialog(
            title: const Text('Error de Inicio de Sesión'),
            content: Text(mensaje),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  // Iniciar sesión con Google (placeholder)
  Future<void> iniciarSesionConGoogle(BuildContext contexto) async {
    if (contexto.mounted) {
      showDialog(
        context: contexto,
        builder: (ctx) => AlertDialog(
          title: const Text('Google Sign-In'),
          content: const Text('Próximamente disponible.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  // Cerrar sesión
  Future<void> cerrarSesion(BuildContext contexto) async {
    // Mostrar diálogo de confirmación
    final confirmar = await showDialog<bool>(
      context: contexto,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cerrar Sesión',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true && contexto.mounted) {
      await _servicio.cerrarSesionAuth();
      await _servicio.limpiarDatosLocales();
      Navigator.pushReplacementNamed(contexto, '/login');
    }
  }

  // Verificar si hay sesión activa
  Future<bool> verificarSesion() async {
    // Verificar tanto Firebase Auth como SharedPreferences
    final firebaseUser = _servicio.obtenerUsuarioActual();
    final sesionLocal = await _servicio.haySesionActiva();
    return firebaseUser != null && sesionLocal;
  }
}
