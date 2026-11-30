import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bill_model.dart';
import '../models/debtor_model.dart';
import '../models/movement_model.dart';
import '../models/user_model.dart';

/// Todo lo que habla con Firebase (Auth y Firestore) y con SharedPreferences.
class ServicioFirebase {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  Future<User?> registrarConCorreo(String correo, String contrasena) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
    return credencial.user;
  }

  Future<User?> iniciarSesionConCorreo(String correo, String contrasena) async {
    final credencial = await _auth.signInWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
    return credencial.user;
  }

  Future<User?> iniciarSesionConGoogle() async {
    // En web se abre la ventana de Google; en el celular usamos google_sign_in.
    if (kIsWeb) {
      final credencial = await _auth.signInWithPopup(GoogleAuthProvider());
      return credencial.user;
    }

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      throw FirebaseAuthException(
        code: 'operation-not-supported',
        message: 'El inicio con Google no está disponible en esta plataforma.',
      );
    }

    final cuentaGoogle = await _googleSignIn.signIn();
    if (cuentaGoogle == null) return null;

    final tokens = await cuentaGoogle.authentication;
    if (tokens.accessToken == null && tokens.idToken == null) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Google no devolvió credenciales de autenticación.',
      );
    }

    final credencialGoogle = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    final credencialFirebase = await _auth.signInWithCredential(
      credencialGoogle,
    );
    return credencialFirebase.user;
  }

  Future<void> enviarCorreoVerificacion() async {
    await _auth.setLanguageCode('es'); // correo en español
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<bool> correoVerificado() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> enviarRecuperacionContrasena(String correo) async {
    await _auth.setLanguageCode('es'); // correo en español
    await _auth.sendPasswordResetEmail(email: correo);
  }

  // Si entró solo con Google, no tiene contraseña propia que cambiar.
  bool entroSoloConGoogle() {
    final proveedores = _auth.currentUser?.providerData ?? [];
    final tieneGoogle = proveedores.any((p) => p.providerId == 'google.com');
    final tieneContrasena = proveedores.any((p) => p.providerId == 'password');
    return tieneGoogle && !tieneContrasena;
  }

  Future<void> cerrarSesionAuth() async {
    await _auth.signOut();
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }

  User? obtenerUsuarioActual() {
    return _auth.currentUser;
  }

  // Cada usuario nuevo empieza con RD$ 5,450 de saldo simulado.
  Future<void> guardarUsuarioEnFirestore(
    String uid,
    String nombre,
    String correo,
  ) async {
    await _firestore.collection('usuarios').doc(uid).set({
      'nombre': nombre,
      'correo': correo,
      'saldoSimulado': 5450.0,
      'fechaRegistro': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> obtenerDatosUsuario(String uid) async {
    final doc = await _firestore.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  Stream<ModeloUsuario?> escucharPerfil() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? ModeloUsuario.fromFirestore(doc) : null);
  }

  // El nombre vive en Firestore, en Auth y en el teléfono; lo cambiamos en los tres.
  Future<void> actualizarNombre(String nombre) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('sin-sesion');

    await _firestore.collection('usuarios').doc(user.uid).set({
      'nombre': nombre,
    }, SetOptions(merge: true));
    await user.updateDisplayName(nombre);
    await guardarNombreUsuario(nombre);
  }

  // CRUD - Crear. Guardamos quién la creó y su nombre para mostrarlo al que paga.
  Future<String> crearCuenta(ModeloCuenta cuenta) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('Debes iniciar sesión para crear una cuenta');
    }
    final datos = cuenta.toMap();
    datos['creadorUid'] = uid;
    datos['creadorNombre'] = await _nombreDelUsuarioActual();
    final docRef = await _firestore.collection('cuentas').add(datos);
    return docRef.id;
  }

  String? get uidActual => _auth.currentUser?.uid;

  // Buscamos primero en Firestore porque el teléfono lo pueden usar varias cuentas.
  Future<String> _nombreDelUsuarioActual() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final doc = await _firestore.collection('usuarios').doc(user.uid).get();
        final nombre = (doc.data()?['nombre'] as String?)?.trim();
        if (nombre != null && nombre.isNotEmpty) return nombre;
      } catch (_) {
        // Sin internet: seguimos con las otras fuentes
      }
      final nombreAuth = user.displayName?.trim();
      if (nombreAuth != null && nombreAuth.isNotEmpty) return nombreAuth;
    }
    return await obtenerNombreUsuario() ?? 'Usuario';
  }

  // Las cuentas creadas antes de guardar el nombre del cobrador no lo tienen;
  // se lo ponemos una sola vez.
  Future<void> completarNombreEnMisCuentas() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final consulta = await _firestore
          .collection('cuentas')
          .where('creadorUid', isEqualTo: uid)
          .get();
      final sinNombre = consulta.docs.where((d) {
        final nombre = d.data()['creadorNombre'];
        return nombre == null || (nombre as String).trim().isEmpty;
      }).toList();
      if (sinNombre.isEmpty) return;

      final nombre = await _nombreDelUsuarioActual();
      final lote = _firestore.batch();
      for (final doc in sinNombre) {
        lote.update(doc.reference, {'creadorNombre': nombre});
      }
      await lote.commit();
    } catch (_) {
      // No es crítico: si falla, se reintenta la próxima vez que abra la app
    }
  }

  // CRUD - Leer. Solo las cuentas del usuario, en tiempo real.
  Stream<List<ModeloCuenta>> obtenerCuentas() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('cuentas')
        .where('creadorUid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          final cuentas = snapshot.docs
              .map((doc) => ModeloCuenta.fromFirestore(doc))
              .toList();
          // Ordenamos aquí (más recientes primero) para no depender
          // de un índice compuesto en Firestore.
          cuentas.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
          return cuentas;
        });
  }

  Future<ModeloCuenta?> obtenerCuentaPorId(String id) async {
    final doc = await _firestore.collection('cuentas').doc(id).get();
    if (doc.exists) {
      return ModeloCuenta.fromFirestore(doc);
    }
    return null;
  }

  Stream<ModeloCuenta?> escucharCuenta(String id) {
    return _firestore
        .collection('cuentas')
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? ModeloCuenta.fromFirestore(doc) : null);
  }

  // CRUD - Actualizar. El dueño de la cuenta no cambia al editarla.
  Future<void> actualizarCuenta(String id, ModeloCuenta cuenta) async {
    final datos = cuenta.toMap()..remove('creadorUid');
    await _firestore.collection('cuentas').doc(id).update(datos);
  }

  Stream<double> escucharSaldo() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(0);
    return _firestore
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => (doc.data()?['saldoSimulado'] ?? 5450.0).toDouble());
  }

  // Usamos una transacción: o se guardan todos los cambios o ninguno.
  // Si dos personas pagan a la vez, la segunda ve los datos ya actualizados.
  Future<void> pagarDeudor(
    String cuentaId,
    String deudorId,
    double abono,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('sin-sesion');

    abono = ModeloDeudor.redondear(abono);
    if (abono <= 0) throw Exception('monto-invalido');

    final cuentaRef = _firestore.collection('cuentas').doc(cuentaId);
    final pagadorRef = _firestore.collection('usuarios').doc(uid);
    final nombrePagador = await _nombreDelUsuarioActual();

    await _firestore.runTransaction((tx) async {
      // Validamos con los datos leídos dentro de la transacción, no con los de la pantalla
      final cuentaDoc = await tx.get(cuentaRef);
      if (!cuentaDoc.exists) throw Exception('cuenta-no-existe');
      final cuenta = ModeloCuenta.fromFirestore(cuentaDoc);

      final indice = cuenta.deudores.indexWhere(
        (d) => d.identificador == deudorId,
      );
      if (indice == -1) throw Exception('cuenta-no-existe');
      final deudor = cuenta.deudores[indice];
      if (deudor.estaPagado) throw Exception('ya-pagado');
      final esElCreador = cuenta.creadorUid == uid;
      if (!esElCreador && deudor.ocupadoPorOtro(uid)) {
        throw Exception('puesto-ocupado');
      }

      if (abono > deudor.restante) throw Exception('excede-deuda');
      if (abono < deudor.minimoPermitido) throw Exception('abono-minimo');

      final pagadorDoc = await tx.get(pagadorRef);
      final saldo = (pagadorDoc.data()?['saldoSimulado'] ?? 5450.0).toDouble();
      if (saldo < abono) throw Exception('saldo-insuficiente');

      // El primer pago deja el puesto a nombre de quien paga
      if (!esElCreador) deudor.asignarPagador(uid, nombrePagador);
      deudor.registrarAbono(abono);
      final completo = deudor.estaPagado;
      tx.update(cuentaRef, {
        'deudores': cuenta.deudores.map((d) => d.toMap()).toList(),
      });

      // Baja el saldo del que paga y sube el del que cobra, con su movimiento cada uno
      if (cuenta.creadorUid != uid) {
        tx.set(pagadorRef, {
          'saldoSimulado': saldo - abono,
        }, SetOptions(merge: true));

        tx.set(pagadorRef.collection('movimientos').doc(), {
          'tipo': 'pago',
          'monto': abono,
          'descripcion': completo
              ? cuenta.titulo
              : 'Abono a "${cuenta.titulo}"',
          'fecha': FieldValue.serverTimestamp(),
        });

        if (cuenta.creadorUid.isNotEmpty) {
          final creadorRef = _firestore
              .collection('usuarios')
              .doc(cuenta.creadorUid);
          tx.update(creadorRef, {'saldoSimulado': FieldValue.increment(abono)});

          tx.set(creadorRef.collection('movimientos').doc(), {
            'tipo': 'cobro',
            'monto': abono,
            'descripcion': completo
                ? '${deudor.nombre} pagó "${cuenta.titulo}"'
                : '${deudor.nombre} abonó a "${cuenta.titulo}"',
            'pagadorUid': uid,
            'fecha': FieldValue.serverTimestamp(),
          });
        }
      }
    });
  }

  // También en transacción: el saldo y el movimiento se guardan juntos.
  Future<void> recargarSaldo(double monto) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('sin-sesion');

    final usuarioRef = _firestore.collection('usuarios').doc(uid);

    await _firestore.runTransaction((tx) async {
      final usuarioDoc = await tx.get(usuarioRef);
      final saldo = (usuarioDoc.data()?['saldoSimulado'] ?? 5450.0).toDouble();

      tx.set(usuarioRef, {
        'saldoSimulado': saldo + monto,
      }, SetOptions(merge: true));
      tx.set(usuarioRef.collection('movimientos').doc(), {
        'tipo': 'recarga',
        'monto': monto,
        'descripcion': 'Recarga de saldo',
        'fecha': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<ModeloMovimiento>> escucharMovimientos() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('movimientos')
        .orderBy('fecha', descending: true)
        .limit(50)
        .snapshots()
        .map((q) => q.docs.map(ModeloMovimiento.fromFirestore).toList());
  }

  // CRUD - Actualizar. Marca a un deudor como pagado completo.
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
            montoPagado: d.monto,
          );
        }
        return d;
      }).toList();

      await _firestore.collection('cuentas').doc(cuentaId).update({
        'deudores': deudoresActualizados.map((d) => d.toMap()).toList(),
      });
    }
  }

  // CRUD - Eliminar.
  Future<void> eliminarCuenta(String id) async {
    await _firestore.collection('cuentas').doc(id).delete();
  }

  // Datos guardados en el teléfono (SharedPreferences): nombre, sesión y último correo.
  Future<void> guardarNombreUsuario(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre_usuario', nombre);
  }

  Future<String?> obtenerNombreUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nombre_usuario');
  }

  Future<void> guardarSesionActiva(bool activa) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sesion_activa', activa);
  }

  Future<bool> haySesionActiva() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('sesion_activa') ?? false;
  }

  Future<void> guardarUltimoCorreo(String correo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ultimo_correo', correo);
  }

  Future<String?> obtenerUltimoCorreo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('ultimo_correo');
  }

  Future<void> limpiarDatosLocales() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sesion_activa', false);
  }
}
