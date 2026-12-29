import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';

enum DeliveryQuoteStatus { idle, loading, ready, failure }

/// Estado de la cotización de envío a domicilio (`POST entregas/cotizar`).
class DeliveryQuoteState extends Equatable {
  const DeliveryQuoteState({
    this.status = DeliveryQuoteStatus.idle,
    this.addressId,
    this.sucursalId,
    this.subtotal,
    this.quote,
    this.error,
  });

  final DeliveryQuoteStatus status;
  final int? addressId;
  final int? sucursalId;
  final double? subtotal;
  final DeliveryQuote? quote;
  final Failure? error;

  bool get isLoading => status == DeliveryQuoteStatus.loading;

  /// Cotización vigente que coincide con la sucursal, dirección y subtotal
  /// actuales del carrito.
  bool isCurrentFor({required int? sucursalId, required double subtotal}) {
    final current = quote;
    final selectedAddress = addressId;
    if (status != DeliveryQuoteStatus.ready ||
        current == null ||
        selectedAddress == null ||
        sucursalId == null) {
      return false;
    }
    return current.matches(
      sucursalId: sucursalId,
      direccionId: selectedAddress,
      subtotal: subtotal,
    );
  }

  /// Hay cotización vigente y el envío está disponible: se puede pedir.
  bool canOrderFor({required int? sucursalId, required double subtotal}) =>
      isCurrentFor(sucursalId: sucursalId, subtotal: subtotal) &&
      quote!.disponible;

  @override
  List<Object?> get props => [
    status,
    addressId,
    sucursalId,
    subtotal,
    quote,
    error,
  ];
}
