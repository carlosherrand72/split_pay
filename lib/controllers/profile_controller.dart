import '../models/user_model.dart';
import '../services/firebase_service.dart';

/// Lógica de la pantalla de Perfil y Ajustes.
class ControladorPerfil {
  final ServicioFirebase _servicio = ServicioFirebase();

  Stream<ModeloUsuario?> escucharPerfil() => _servicio.escucharPerfil();

  String correoActual() => _servicio.obtenerUsuarioActual()?.email ?? '';

  bool entroSoloConGoogle() => _servicio.entroSoloConGoogle();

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
