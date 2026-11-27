/// Una persona que debe una parte de la cuenta.
///
/// Puede pagar en abonos: [montoPagado] va sumando y el [estado]
/// se calcula solo a partir de cuánto lleva pagado.
class ModeloDeudor {
  /// Abono más pequeño que se acepta (evita pagos de RD\$ 1).
  static const double abonoMinimo = 50;

  final String identificador;
  String nombre;
  final double monto; // lo que debe en total
  double montoPagado; // lo que lleva pagado (suma de abonos)
  late String estado; // 'Pendiente', 'Parcial' o 'Pagado'

  /// true si el nombre lo puso la app ("Persona 3") y no el creador.
  /// Así sabemos que podemos cambiarlo por el nombre real de quien paga.
  bool nombreGenerico;

  /// uid de la persona que pagó este puesto por primera vez ('' si nadie).
  /// Desde ese momento solo esa persona puede seguir abonando aquí.
  String pagadorUid;

  ModeloDeudor({
    required this.identificador,
    required this.nombre,
    required this.monto,
    double? montoPagado,
    String estado = 'Pendiente',
    this.nombreGenerico = false,
    this.pagadorUid = '',
  }) : montoPagado = montoPagado ?? (estado == 'Pagado' ? monto : 0) {
    // Cuentas viejas no tienen montoPagado: si decían "Pagado",
    // asumimos que pagaron todo. El estado siempre se recalcula.
    this.estado = calcularEstado(monto, this.montoPagado);
  }

  /// Lo que le falta por pagar (nunca negativo).
  double get restante {
    final falta = redondear(monto - montoPagado);
    return falta < 0 ? 0 : falta;
  }

  bool get estaPagado => restante == 0;

  /// El abono mínimo es RD\$ 50, salvo que le falte menos que eso:
  /// entonces puede pagar lo que le falta para terminar.
  double get minimoPermitido =>
      restante < abonoMinimo ? restante : abonoMinimo;

  /// true si el puesto ya lo tomó otra persona distinta a [uid].
  bool ocupadoPorOtro(String uid) =>
      pagadorUid.isNotEmpty && pagadorUid != uid;

  /// La primera vez que alguien paga, el puesto queda a su nombre.
  /// Si el nombre era genérico, se cambia por el nombre real.
  void asignarPagador(String uid, String nombreReal) {
    if (pagadorUid.isEmpty) pagadorUid = uid;
    if (nombreGenerico && nombreReal.trim().isNotEmpty) {
      nombre = nombreReal.trim();
      nombreGenerico = false;
    }
  }

  /// Suma un abono y recalcula el estado.
  void registrarAbono(double abono) {
    montoPagado = redondear(montoPagado + abono);
    estado = calcularEstado(monto, montoPagado);
  }

  static String calcularEstado(double monto, double pagado) {
    if (redondear(monto - pagado) <= 0) return 'Pagado';
    if (pagado > 0) return 'Parcial';
    return 'Pendiente';
  }

  /// Redondea a centavos. Con decimales, 0.1 + 0.2 no da exacto 0.3;
  /// redondeando evitamos deudas de "RD\$ 0.0000001".
  static double redondear(double valor) => (valor * 100).round() / 100;

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'identificador': identificador,
      'nombre': nombre,
      'monto': monto,
      'montoPagado': montoPagado,
      'estado': estado,
      'nombreGenerico': nombreGenerico,
      'pagadorUid': pagadorUid,
    };
  }

  // Crear desde un Map de Firestore
  factory ModeloDeudor.fromMap(Map<String, dynamic> mapa) {
    final nombre = (mapa['nombre'] ?? '') as String;
    return ModeloDeudor(
      identificador: mapa['identificador'] ?? '',
      nombre: nombre,
      // Cuentas viejas no traen este dato: si se llama "Persona N",
      // fue un nombre puesto por la app.
      nombreGenerico: mapa['nombreGenerico'] as bool? ??
          RegExp(r'^Persona \d+$').hasMatch(nombre),
      pagadorUid: mapa['pagadorUid'] ?? '',
      monto: (mapa['monto'] ?? 0).toDouble(),
      montoPagado: (mapa['montoPagado'] as num?)?.toDouble(),
      estado: mapa['estado'] ?? 'Pendiente',
    );
  }
}
