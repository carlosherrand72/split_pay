import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

        // Enviar el enlace de verificación al correo
        await _servicio.enviarCorreoVerificacion();

        // Guardar datos en SharedPreferences
        // (la sesión se marca activa solo cuando verifique el correo)
        await _servicio.guardarUltimoCorreo(correo);
        await _servicio.guardarNombreUsuario(nombre);

        if (contexto.mounted) {
          ScaffoldMessenger.of(contexto).showSnackBar(
            const SnackBar(
              content: Text('Cuenta creada. Revisa tu correo para verificarla'),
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
        // Si el correo no está verificado, no entra al Dashboard
        if (!user.emailVerified) {
          await _servicio.enviarCorreoVerificacion();
          if (contexto.mounted) {
            Navigator.pushReplacementNamed(contexto, '/verificar-correo');
          }
          return;
        }

        // Obtener nombre del usuario desde Firestore
        final datos = await _servicio.obtenerDatosUsuario(user.uid);
        final nombre =
            datos?['nombre'] ?? user.displayName ?? correo.split('@').first;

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
        case 'too-many-requests':
          mensaje = 'Demasiados intentos. Espera unos minutos';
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

  // Iniciar sesión con Google (Firebase Auth)
  Future<void> iniciarSesionConGoogle(BuildContext contexto) async {
    try {
      final user = await _servicio.iniciarSesionConGoogle();
      if (user == null) return;

      final datos = await _servicio.obtenerDatosUsuario(user.uid);
      final nombre =
          datos?['nombre']?.toString() ??
          user.displayName ??
          user.email?.split('@').first ??
          'Usuario';

      if (datos == null) {
        await _servicio.guardarUsuarioEnFirestore(
          user.uid,
          nombre,
          user.email ?? '',
        );
      }

      await _servicio.guardarSesionActiva(true);
      await _servicio.guardarUltimoCorreo(user.email ?? '');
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
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user') return;

      final mensaje = switch (e.code) {
        'account-exists-with-different-credential' => 'Ya existe una cuenta con ese correo. Inicia sesión con el método que usaste al registrarte.',
        'operation-not-allowed' =>
          'El inicio de sesión con Google no está habilitado en Firebase.',
        'operation-not-supported' => 'El inicio de sesión con Google no está disponible en esta plataforma.',
        'network-request-failed' =>
          'No se pudo conectar. Revisa tu conexión a internet.',
        _ => 'No se pudo iniciar sesión con Google: ${e.message ?? e.code}',
      };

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
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_canceled' || e.code == 'canceled') return;

      if (contexto.mounted) {
        showDialog(
          context: contexto,
          builder: (ctx) => AlertDialog(
            title: const Text('Error de Inicio de Sesión'),
            content: Text(
              'No se pudo iniciar sesión con Google: ${e.message ?? e.code}',
            ),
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
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && contexto.mounted) {
      await _servicio.cerrarSesionAuth();
      await _servicio.limpiarDatosLocales();
      if (contexto.mounted) {
        // Borra todas las pantallas anteriores: al salir no se puede
        // volver atrás al Dashboard ni al Perfil
        Navigator.pushNamedAndRemoveUntil(contexto, '/login', (_) => false);
      }
    }
  }

  // =============================================
  // RECUPERAR CONTRASEÑA
  // =============================================

  /// Envía el enlace de recuperación al correo.
  /// Devuelve null si salió bien, o un mensaje de error para mostrar.
  Future<String?> enviarRecuperacion(String correo) async {
    try {
      await _servicio.enviarRecuperacionContrasena(correo.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          return 'El correo no es válido';
        case 'user-not-found':
          return 'No existe una cuenta con ese correo';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera unos minutos';
        case 'network-request-failed':
          return 'Sin conexión. Revisa tu internet';
        default:
          return 'No se pudo enviar el enlace. Intenta de nuevo';
      }
    }
  }

  // Verificar si hay sesión activa
  Future<bool> verificarSesion() async {
    // Verificar Firebase Auth, correo verificado y SharedPreferences
    final firebaseUser = _servicio.obtenerUsuarioActual();
    final sesionLocal = await _servicio.haySesionActiva();
    return firebaseUser != null && firebaseUser.emailVerified && sesionLocal;
  }

  // =============================================
  // VERIFICACIÓN DE CORREO
  // =============================================

  // Correo del usuario actual (para mostrarlo en pantalla)
  String correoActual() {
    return _servicio.obtenerUsuarioActual()?.email ?? '';
  }

  // Reenviar el enlace de verificación
  Future<void> reenviarVerificacion(BuildContext contexto) async {
    try {
      await _servicio.enviarCorreoVerificacion();
      if (contexto.mounted) {
        ScaffoldMessenger.of(contexto).showSnackBar(
          const SnackBar(content: Text('Te enviamos un nuevo enlace')),
        );
      }
    } on FirebaseAuthException {
      if (contexto.mounted) {
        ScaffoldMessenger.of(contexto).showSnackBar(
          const SnackBar(
            content: Text('Espera unos minutos antes de pedir otro enlace'),
          ),
        );
      }
    }
  }

  // Revisar si ya verificó; si sí, abrir sesión y entrar al Dashboard
  Future<void> comprobarVerificacion(BuildContext contexto) async {
    final verificado = await _servicio.correoVerificado();

    if (!verificado) {
      if (contexto.mounted) {
        ScaffoldMessenger.of(contexto).showSnackBar(
          const SnackBar(content: Text('Aún no has verificado tu correo')),
        );
      }
      return;
    }

    final user = _servicio.obtenerUsuarioActual()!;
    final datos = await _servicio.obtenerDatosUsuario(user.uid);
    final nombre = datos?['nombre'] ?? user.displayName ?? 'Usuario';

    await _servicio.guardarSesionActiva(true);
    await _servicio.guardarUltimoCorreo(user.email ?? '');
    await _servicio.guardarNombreUsuario(nombre);

    if (contexto.mounted) {
      Navigator.pushReplacementNamed(contexto, '/dashboard');
    }
  }

  // Salir de la pantalla de verificación (cerrar sesión sin preguntar)
  Future<void> salirDeVerificacion(BuildContext contexto) async {
    await _servicio.cerrarSesionAuth();
    await _servicio.limpiarDatosLocales();
    if (contexto.mounted) {
      Navigator.pushReplacementNamed(contexto, '/login');
    }
  }
}
