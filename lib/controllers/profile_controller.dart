import '../models/user_model.dart';
import '../services/firebase_service.dart';

/// Lógica de la pantalla de Perfil y Ajustes.
class ControladorPerfil {
  final ServicioFirebase _servicio = ServicioFirebase();

  /// Datos del usuario en tiempo real.
  Stream<ModeloUsuario?> escucharPerfil() => _servicio.escucharPerfil();

  /// Correo de la sesión actual (viene de Firebase Auth).
  String correoActual() => _servicio.obtenerUsuarioActual()?.email ?? '';

  /// Si entró solo con Google no tiene contraseña que cambiar.
  bool entroSoloConGoogle() => _servicio.entroSoloConGoogle();

  /// Devuelve un mensaje de error, o null si el nombre es válido.
  String? validarNombre(String? valor) {
    final nombre = valor?.trim() ?? '';
    if (nombre.isEmpty) return 'El nombre es obligatorio';
    if (nombre.length < 2) return 'Mínimo 2 caracteres';
    if (nombre.length > 40) return 'Máximo 40 caracteres';
    return null;
  }

  /// Guarda el nombre nuevo. Devuelve null si salió bien, o un error.
  Future<String?> cambiarNombre(String nombre) async {
    try {
      await _servicio.actualizarNombre(nombre.trim());
      return null;
    } catch (_) {
      return 'No se pudo guardar el nombre. Revisa tu conexión.';
    }
  }
}
