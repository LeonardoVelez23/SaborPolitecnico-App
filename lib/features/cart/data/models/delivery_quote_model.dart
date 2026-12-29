import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';

/// Respuesta de `POST /entregas/cotizar`:
/// `{disponible, motivo, distancia_km, costo_envio, minimo, minutos_extra}`.
abstract final class DeliveryQuoteModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static DeliveryQuote fromJson(
    Object? json, {
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  }) {
    if (json case {'disponible': final bool disponible}) {
      return DeliveryQuote(
        disponible: disponible,
        motivo: DeliveryUnavailableReason.tryParse(json['motivo']),
        distanciaKm: _nonNegativeDouble(json['distancia_km']),
        costoEnvio: _nonNegativeDouble(json['costo_envio']) ?? 0,
        minimo: _nonNegativeDouble(json['minimo']) ?? 0,
        minutosExtra: _nonNegativeInt(json['minutos_extra']) ?? 0,
        sucursalId: sucursalId,
        direccionId: direccionId,
        subtotal: subtotal,
      );
    }
    throw _invalid;
  }

  static double? _nonNegativeDouble(Object? value) {
    final number = switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s.trim()),
      _ => null,
    };
    if (number == null || !number.isFinite || number < 0) return null;
    return number;
  }

  static int? _nonNegativeInt(Object? value) {
    final number = switch (value) {
      final num n when n.isFinite => n.round(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };
    return number == null || number < 0 ? null : number;
  }
}
