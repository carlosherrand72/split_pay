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

class ServicioFirebase {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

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

  // Iniciar sesión con Google y autenticar la cuenta en Firebase Auth.
  Future<User?> iniciarSesionConGoogle() async {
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

  // Enviar el enlace de verificación al correo del usuario actual
  Future<void> enviarCorreoVerificacion() async {
    await _auth.setLanguageCode('es'); // correo en español
    await _auth.currentUser?.sendEmailVerification();
  }

  // Recargar el usuario desde Firebase y devolver si ya verificó su correo
  Future<bool> correoVerificado() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  // Enviar el enlace para crear una contraseña nueva (recuperar contraseña)
  Future<void> enviarRecuperacionContrasena(String correo) async {
    await _auth.setLanguageCode('es'); // correo en español
    await _auth.sendPasswordResetEmail(email: correo);
  }

  // ¿El usuario entró solo con Google? (entonces no tiene contraseña propia)
  bool entroSoloConGoogle() {
    final proveedores = _auth.currentUser?.providerData ?? [];
    final tieneGoogle = proveedores.any((p) => p.providerId == 'google.com');
    final tieneContrasena = proveedores.any((p) => p.providerId == 'password');
    return tieneGoogle && !tieneContrasena;
  }

  // Cerrar sesión de Firebase Auth
  Future<void> cerrarSesionAuth() async {
    await _auth.signOut();
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }

  // Obtener usuario actual
  User? obtenerUsuarioActual() {
    return _auth.currentUser;
  }

  // Guardar datos del usuario en Firestore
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

  // Obtener datos del usuario desde Firestore
  Future<Map<String, dynamic>?> obtenerDatosUsuario(String uid) async {
    final doc = await _firestore.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  // =============================================
  // PERFIL DEL USUARIO
  // =============================================

  /// Datos del usuario en tiempo real (nombre, correo, saldo y fecha).
  Stream<ModeloUsuario?> escucharPerfil() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? ModeloUsuario.fromFirestore(doc) : null);
  }

  /// Cambia el nombre en los tres lugares donde vive:
  /// Firestore, Firebase Auth y el teléfono (SharedPreferences).
  Future<void> actualizarNombre(String nombre) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('sin-sesion');

    await _firestore
        .collection('usuarios')
        .doc(user.uid)
        .set({'nombre': nombre}, SetOptions(merge: true));
    await user.updateDisplayName(nombre);
    await guardarNombreUsuario(nombre);
  }

  // =============================================
  // CRUD DE CUENTAS (Firestore)
  // =============================================

  // CREAR - Guardar una nueva cuenta, marcada con el uid de su dueño
  Future<String> crearCuenta(ModeloCuenta cuenta) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('Debes iniciar sesión para crear una cuenta');
    }
    final datos = cuenta.toMap();
    datos['creadorUid'] = uid;
    // Guardamos el nombre de quien cobra para mostrarlo a quien paga
    datos['creadorNombre'] = await _nombreDelUsuarioActual();
    final docRef = await _firestore.collection('cuentas').add(datos);
    return docRef.id;
  }

  /// uid de quien tiene la sesión abierta (null si nadie).
  String? get uidActual => _auth.currentUser?.uid;

  /// Nombre de quien está usando la app. Primero Firestore (es la fuente
  /// real y no se mezcla entre cuentas), luego Auth y por último el teléfono.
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

  /// Las cuentas creadas antes de guardar el nombre no lo tienen.
  /// Se lo ponemos una vez, desde el dueño, para que quien paga lo vea.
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

  // LEER - Solo las cuentas del usuario que inició sesión (tiempo real)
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

  // LEER - Obtener una cuenta por ID
  Future<ModeloCuenta?> obtenerCuentaPorId(String id) async {
    final doc = await _firestore.collection('cuentas').doc(id).get();
    if (doc.exists) {
      return ModeloCuenta.fromFirestore(doc);
    }
    return null;
  }

  // LEER - Escuchar una sola cuenta en tiempo real (carrusel de QR)
  Stream<ModeloCuenta?> escucharCuenta(String id) {
    return _firestore
        .collection('cuentas')
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? ModeloCuenta.fromFirestore(doc) : null);
  }

  // ACTUALIZAR - Modificar una cuenta existente
  Future<void> actualizarCuenta(String id, ModeloCuenta cuenta) async {
    // El dueño de la cuenta nunca cambia al editarla
    final datos = cuenta.toMap()..remove('creadorUid');
    await _firestore.collection('cuentas').doc(id).update(datos);
  }

  // SALDO SIMULADO - escuchar el saldo del usuario en tiempo real
  Stream<double> escucharSaldo() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(0);
    return _firestore
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => (doc.data()?['saldoSimulado'] ?? 5450.0).toDouble());
  }

  // PAGAR - Marca la parte como pagada y mueve el saldo, todo junto.
  // Una transacción hace que o se hagan todos los cambios o ninguno.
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
    // Nombre real del que paga, por si el puesto se llama "Persona N"
    final nombrePagador = await _nombreDelUsuarioActual();

    await _firestore.runTransaction((tx) async {
      // 1. Leer la cuenta y comprobar que se puede pagar
      final cuentaDoc = await tx.get(cuentaRef);
      if (!cuentaDoc.exists) throw Exception('cuenta-no-existe');
      final cuenta = ModeloCuenta.fromFirestore(cuentaDoc);

      final indice =
          cuenta.deudores.indexWhere((d) => d.identificador == deudorId);
      if (indice == -1) throw Exception('cuenta-no-existe');
      final deudor = cuenta.deudores[indice];
      if (deudor.estaPagado) throw Exception('ya-pagado');
      final esElCreador = cuenta.creadorUid == uid;
      if (!esElCreador && deudor.ocupadoPorOtro(uid)) {
        throw Exception('puesto-ocupado');
      }

      // 2. Validar el abono contra lo que falta (leído AHORA, dentro de
      //    la transacción: si otro abonó hace un segundo, ya lo vemos)
      if (abono > deudor.restante) throw Exception('excede-deuda');
      if (abono < deudor.minimoPermitido) throw Exception('abono-minimo');

      // 3. Comprobar que el saldo alcanza
      final pagadorDoc = await tx.get(pagadorRef);
      final saldo =
          (pagadorDoc.data()?['saldoSimulado'] ?? 5450.0).toDouble();
      if (saldo < abono) throw Exception('saldo-insuficiente');

      // 4. El puesto queda a nombre de quien paga (si no es el creador)
      //    y se suma el abono (el estado se recalcula solo)
      if (!esElCreador) deudor.asignarPagador(uid, nombrePagador);
      deudor.registrarAbono(abono);
      final completo = deudor.estaPagado;
      tx.update(cuentaRef, {
        'deudores': cuenta.deudores.map((d) => d.toMap()).toList(),
      });

      // 5. Mover el dinero simulado: baja el que paga, sube el que cobra
      //    (si quien paga es el mismo que cobra, el saldo no cambia)
      if (cuenta.creadorUid != uid) {
        tx.set(pagadorRef, {'saldoSimulado': saldo - abono},
            SetOptions(merge: true));

        // Movimiento del que paga (queda en su historial)
        tx.set(pagadorRef.collection('movimientos').doc(), {
          'tipo': 'pago',
          'monto': abono,
          'descripcion':
              completo ? cuenta.titulo : 'Abono a "${cuenta.titulo}"',
          'fecha': FieldValue.serverTimestamp(),
        });

        if (cuenta.creadorUid.isNotEmpty) {
          final creadorRef =
              _firestore.collection('usuarios').doc(cuenta.creadorUid);
          tx.update(creadorRef, {
            'saldoSimulado': FieldValue.increment(abono),
          });

          // Movimiento del que cobra (queda en el historial del creador)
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

  // =============================================
  // RECARGAS Y MOVIMIENTOS (saldo simulado)
  // =============================================

  /// Suma [monto] al saldo y guarda el movimiento, todo en una transacción:
  /// o se hacen las dos cosas o ninguna.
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

  /// Últimos movimientos del usuario, del más nuevo al más viejo.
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
