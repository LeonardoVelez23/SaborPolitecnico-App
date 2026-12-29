import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

/// Reglas puras del flujo de entregas del repartidor (M14, fase 1).
abstract final class DeliveryRules {
  /// Código de retiro válido: exactamente 4 dígitos.
  static bool isValidCode(String? code) =>
      code != null && RegExp(r'^\d{4}$').hasMatch(code.trim());

  /// Minutos transcurridos desde que el pedido está listo; `null` si no se
  /// conoce el instante.
  static int? readyMinutes(DeliveryOrder order, DateTime now) {
    final since = order.readySince;
    if (since == null) return null;
    final minutes = now.difference(since).inMinutes;
    return minutes < 0 ? 0 : minutes;
  }

  /// El servidor bloqueó los intentos de código (429 o `codigo_bloqueado`).
  static bool isCodeBlocked(Failure failure) =>
      failure is ServerFailure &&
      (failure.statusCode == 429 || failure.apiCode == 'codigo_bloqueado');

  /// El pedido ya estaba pagado y se envió `cobro_efectivo: true` (409).
  static bool isAlreadyPaidConflict(Failure failure) =>
      failure is ServerFailure &&
      failure.statusCode == 409 &&
      failure.apiCode == 'ya_pagado';

  /// El pedido aún no está pagado y faltó `cobro_efectivo: true` (409).
  static bool isCashRequiredConflict(Failure failure) =>
      failure is ServerFailure &&
      failure.statusCode == 409 &&
      failure.apiCode == 'cobro_requerido';

  /// Conflicto al tomar un pedido disponible (ya lo tomó otro repartidor).
  static bool isTakeConflict(Failure failure) =>
      failure is ServerFailure && failure.statusCode == 409;

  /// Código incorrecto devuelto al intentar entregar (400).
  static bool isWrongCode(Failure failure) =>
      failure is ServerFailure && failure.statusCode == 400;

  /// Indica si hay un teléfono utilizable para llamar al cliente.
  static bool hasCallablePhone(String? raw) {
    if (raw == null) return false;
    return raw.replaceAll(RegExp(r'[^0-9]'), '').isNotEmpty;
  }
}
