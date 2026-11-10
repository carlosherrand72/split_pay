import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bill_model.dart';
import '../models/debtor_model.dart';

class ServicioFirebase {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =============================================
  // AUTENTICACIÓN (Firebase Auth)
  // =============================================

  // Registrar nuevo usuario con correo y contraseña
  Future<User?> registrarConCorreo(String correo, String contrasena) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
    return credencial.user;
  }

  // Iniciar sesión con correo y contraseña
  Future<User?> iniciarSesionConCorreo(String correo, String contrasena) async {
    final credencial = await _auth.signInWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
    return credencial.user;
  }

  // Cerrar sesión de Firebase Auth
  Future<void> cerrarSesionAuth() async {
    await _auth.signOut();
  }

  // Obtener usuario actual
  User? obtenerUsuarioActual() {
    return _auth.currentUser;
  }

  // Guardar datos del usuario en Firestore
  Future<void> guardarUsuarioEnFirestore(String uid, String nombre, String correo) async {
    await _firestore.collection('usuarios').doc(uid).set({
      'nombre': nombre,
      'correo': correo,
      'saldoSimulado': 5450.0,
      'fechaRegistro': FieldValue.serverTimestamp(),
    });
  }

  // Obtener datos del usuario desde Firestore
  Future<Map<String, dynamic>?> obtenerDatosUsuario(String uid) async {
    final doc = await _firestore.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  // =============================================
  // CRUD DE CUENTAS (Firestore)
  // =============================================

  // CREAR - Guardar una nueva cuenta
  Future<String> crearCuenta(ModeloCuenta cuenta) async {
    final docRef = await _firestore.collection('cuentas').add(cuenta.toMap());
    return docRef.id;
  }

  // LEER - Obtener todas las cuentas (stream en tiempo real)
  Stream<List<ModeloCuenta>> obtenerCuentas() {
    return _firestore
        .collection('cuentas')
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ModeloCuenta.fromFirestore(doc))
            .toList());
  }

  // LEER - Obtener una cuenta por ID
  Future<ModeloCuenta?> obtenerCuentaPorId(String id) async {
    final doc = await _firestore.collection('cuentas').doc(id).get();
    if (doc.exists) {
      return ModeloCuenta.fromFirestore(doc);
    }
    return null;
  }

  // ACTUALIZAR - Modificar una cuenta existente
  Future<void> actualizarCuenta(String id, ModeloCuenta cuenta) async {
    await _firestore.collection('cuentas').doc(id).update(cuenta.toMap());
  }

  // ACTUALIZAR - Marcar deudor como pagado
  Future<void> marcarDeudorPagado(String cuentaId, String deudorId) async {
    final doc = await _firestore.collection('cuentas').doc(cuentaId).get();
    if (doc.exists) {
      final cuenta = ModeloCuenta.fromFirestore(doc);
      final deudoresActualizados = cuenta.deudores.map((d) {
        if (d.identificador == deudorId) {
          return ModeloDeudor(
            identificador: d.identificador,
            nombre: d.nombre,
            monto: d.monto,
            estado: 'Pagado',
          );
        }
        return d;
      }).toList();

      await _firestore.collection('cuentas').doc(cuentaId).update({
        'deudores': deudoresActualizados.map((d) => d.toMap()).toList(),
      });
    }
  }

  // ELIMINAR - Borrar una cuenta
  Future<void> eliminarCuenta(String id) async {
    await _firestore.collection('cuentas').doc(id).delete();
  }

  // =============================================
  // SHARED PREFERENCES (Persistencia Local)
  // =============================================

  // Guardar nombre de usuario en local
  Future<void> guardarNombreUsuario(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre_usuario', nombre);
  }

  // Obtener nombre de usuario guardado
  Future<String?> obtenerNombreUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nombre_usuario');
  }

  // Guardar si el usuario ya inició sesión
  Future<void> guardarSesionActiva(bool activa) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sesion_activa', activa);
  }

  // Verificar si hay sesión activa
  Future<bool> haySesionActiva() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('sesion_activa') ?? false;
  }

  // Guardar correo del último login
  Future<void> guardarUltimoCorreo(String correo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ultimo_correo', correo);
  }

  // Obtener correo del último login
  Future<String?> obtenerUltimoCorreo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('ultimo_correo');
  }

  // Limpiar datos locales al cerrar sesión
  Future<void> limpiarDatosLocales() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sesion_activa', false);
  }
}
