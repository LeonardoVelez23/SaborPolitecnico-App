import 'package:equatable/equatable.dart';

/// Estado de una entrega vista por el repartidor (`GET /entregas`, M14).
enum DeliveryStatus {
  listo('listo'),
  enCamino('en camino'),

  /// Estado futuro o no reconocido: nunca debe romper la pantalla.
  desconocido('');

  const DeliveryStatus(this.apiValue);

  final String apiValue;

  static DeliveryStatus fromApi(Object? value) {
    if (value is String && value.isNotEmpty) {
      for (final status in values) {
        if (status != desconocido && status.apiValue == value) return status;
      }
    }
    return desconocido;
  }
}

/// Producto de una entrega con su indicación para cocina/entrega.
class DeliveryLine extends Equatable {
  const DeliveryLine({required this.nombre, required this.cantidad, this.nota});

  final String nombre;
  final int cantidad;
  final String? nota;

  @override
  List<Object?> get props => [nombre, cantidad, nota];
}

/// Dirección de entrega de un pedido asignado al repartidor (RN-93).
///
/// Dato personal: vive solo en memoria; `toString` lo redacta para que nunca
/// termine en logs ni reportes de fallos.
class DeliveryDestination extends Equatable {
  const DeliveryDestination({
    required this.alias,
    required this.calle,
    this.referencia,
    this.latitud,
    this.longitud,
  });

  final String alias;
  final String calle;
  final String? referencia;
  final double? latitud;
  final double? longitud;

  bool get hasCoordinates => latitud != null && longitud != null;

  @override
  List<Object?> get props => [alias, calle, referencia, latitud, longitud];

  @override
  String toString() => 'DeliveryDestination(redacted)';
}

/// Datos de contacto del cliente de una entrega asignada (RN-93).
///
/// Dato personal: vive solo en memoria; `toString` lo redacta.
class DeliveryCustomer extends Equatable {
  const DeliveryCustomer({required this.nombre, this.telefono});

  final String nombre;
  final String? telefono;

  @override
  List<Object?> get props => [nombre, telefono];

  @override
  String toString() => 'DeliveryCustomer(redacted)';
}

/// Pedido en la pantalla «Entregas» del repartidor (`GET /entregas`, M14).
class DeliveryOrder extends Equatable {
  const DeliveryOrder({
    required this.id,
    required this.estado,
    required this.total,
    required this.lines,
    required this.isMine,
    this.costoEnvio = 0,
    this.distanciaKm,
    this.pagado = false,
    this.readySince,
    this.enCaminoEn,
    this.codigoBloqueado = false,
    this.estadoRaw,
    this.cliente,
    this.direccion,
  });

  final int id;
  final DeliveryStatus estado;
  final double total;
  final double costoEnvio;
  final double? distanciaKm;
  final bool pagado;
  final List<DeliveryLine> lines;
  final bool isMine;

  /// Momento desde el que el pedido está listo (o su creación si falta).
  final DateTime? readySince;

  /// Momento en que el repartidor marcó «En camino».
  final DateTime? enCaminoEn;

  /// Intentos de código agotados (`codigo_bloqueado`).
  final bool codigoBloqueado;

  /// Texto crudo recibido cuando [estado] es [DeliveryStatus.desconocido].
  final String? estadoRaw;

  /// Solo presente en `mias` (RN-93).
  final DeliveryCustomer? cliente;

  /// Solo presente en `mias` (RN-93).
  final DeliveryDestination? direccion;

  bool get canTake => !isMine && estado == DeliveryStatus.listo;

  bool get canStartRoute => isMine && estado == DeliveryStatus.listo;

  bool get canDeliver => isMine && estado == DeliveryStatus.enCamino;

  bool get requiresCashCollection => !pagado;

  DeliveryOrder copyWith({bool? pagado, bool? codigoBloqueado}) =>
      DeliveryOrder(
        id: id,
        estado: estado,
        total: total,
        costoEnvio: costoEnvio,
        distanciaKm: distanciaKm,
        pagado: pagado ?? this.pagado,
        lines: lines,
        isMine: isMine,
        readySince: readySince,
        enCaminoEn: enCaminoEn,
        codigoBloqueado: codigoBloqueado ?? this.codigoBloqueado,
        estadoRaw: estadoRaw,
        cliente: cliente,
        direccion: direccion,
      );

  @override
  List<Object?> get props => [
    id,
    estado,
    total,
    costoEnvio,
    distanciaKm,
    pagado,
    lines,
    isMine,
    readySince,
    enCaminoEn,
    codigoBloqueado,
    estadoRaw,
    cliente,
    direccion,
  ];

  @override
  String toString() => 'DeliveryOrder(#$id, ${estado.name}, mine: $isMine)';
}

/// Respuesta de `GET /entregas`: pedidos disponibles y pedidos del repartidor.
class DeliveriesBoard extends Equatable {
  const DeliveriesBoard({this.mias = const [], this.disponibles = const []});

  final List<DeliveryOrder> mias;
  final List<DeliveryOrder> disponibles;

  bool get isEmpty => mias.isEmpty && disponibles.isEmpty;

  @override
  List<Object?> get props => [mias, disponibles];
}
