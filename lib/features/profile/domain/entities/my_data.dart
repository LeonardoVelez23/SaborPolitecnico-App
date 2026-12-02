import 'package:equatable/equatable.dart';

/// Datos personales que el sistema guarda del cliente (LOPDP: acceso y
/// portabilidad).
class MyData extends Equatable {
  const MyData({
    required this.identificacion,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.pedidos,
    required this.exportJson,
    this.telefono,
    this.tipoCliente,
    this.registradoEn,
    this.legalVersion,
    this.legalAceptadoEn,
  });

  final String identificacion;
  final String nombres;
  final String apellidos;
  final String correo;
  final String? telefono;

  /// Obsoleto: solo llega si quedó guardado de antes (ya no se pide).
  final String? tipoCliente;
  final DateTime? registradoEn;

  /// Versión de los términos aceptada al registrarse (null si lo registró
  /// el personal).
  final String? legalVersion;
  final DateTime? legalAceptadoEn;

  /// Cantidad de pedidos registrados.
  final int pedidos;

  /// Todo lo anterior y el detalle de los pedidos, en JSON legible, para
  /// descargarlo.
  final String exportJson;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  @override
  List<Object?> get props => [
    identificacion,
    nombres,
    apellidos,
    correo,
    telefono,
    tipoCliente,
    registradoEn,
    legalVersion,
    legalAceptadoEn,
    pedidos,
    exportJson,
  ];
}
