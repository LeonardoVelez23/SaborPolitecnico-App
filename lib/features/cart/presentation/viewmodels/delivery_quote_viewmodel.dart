import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/quote_delivery_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_state.dart';

/// Cotización en vivo del envío a domicilio (`POST entregas/cotizar`).
///
/// Aplica un debounce de 400 ms al cambiar dirección, subtotal o sucursal y
/// descarta cualquier respuesta vieja que llegue fuera de orden.
class DeliveryQuoteViewModel extends Cubit<DeliveryQuoteState> {
  DeliveryQuoteViewModel(
    this._quoteDelivery, {
    this.debounceDelay = const Duration(milliseconds: 400),
  }) : super(const DeliveryQuoteState());

  final QuoteDeliveryUseCase _quoteDelivery;
  final Duration debounceDelay;

  Timer? _debounce;
  int _requestSeq = 0;

  /// Actualiza los parámetros de cotización; si cambiaron, invalida la
  /// cotización anterior de inmediato y programa la consulta tras
  /// [debounceDelay].
  void sync({
    required int? sucursalId,
    required int? addressId,
    required double subtotal,
  }) {
    if (sucursalId == null || addressId == null || subtotal <= 0) {
      _debounce?.cancel();
      _requestSeq++;
      emit(
        DeliveryQuoteState(
          addressId: addressId,
          sucursalId: sucursalId,
          subtotal: subtotal > 0 ? subtotal : null,
        ),
      );
      return;
    }

    final sameParams =
        state.sucursalId == sucursalId &&
        state.addressId == addressId &&
        state.subtotal != null &&
        (state.subtotal! - subtotal).abs() < 0.005;

    if (sameParams &&
        (state.status == DeliveryQuoteStatus.loading ||
            state.status == DeliveryQuoteStatus.ready)) {
      return;
    }

    _debounce?.cancel();
    final seq = ++_requestSeq;
    emit(
      DeliveryQuoteState(
        status: DeliveryQuoteStatus.loading,
        addressId: addressId,
        sucursalId: sucursalId,
        subtotal: subtotal,
      ),
    );
    _debounce = Timer(
      debounceDelay,
      () => unawaited(
        _fetch(
          seq: seq,
          sucursalId: sucursalId,
          addressId: addressId,
          subtotal: subtotal,
        ),
      ),
    );
  }

  /// Cambia la dirección seleccionada y vuelve a cotizar.
  void selectAddress(
    int? addressId, {
    required int? sucursalId,
    required double subtotal,
  }) => sync(sucursalId: sucursalId, addressId: addressId, subtotal: subtotal);

  /// Reintenta inmediatamente la última cotización fallida.
  void retry() {
    final sucursalId = state.sucursalId;
    final addressId = state.addressId;
    final subtotal = state.subtotal;
    if (sucursalId == null || addressId == null || subtotal == null) return;
    _debounce?.cancel();
    final seq = ++_requestSeq;
    emit(
      DeliveryQuoteState(
        status: DeliveryQuoteStatus.loading,
        addressId: addressId,
        sucursalId: sucursalId,
        subtotal: subtotal,
      ),
    );
    unawaited(
      _fetch(
        seq: seq,
        sucursalId: sucursalId,
        addressId: addressId,
        subtotal: subtotal,
      ),
    );
  }

  /// Limpia la cotización (p. ej. al vaciar o enviar el pedido), conservando
  /// la dirección elegida si se desea.
  void clear({bool keepAddress = true}) {
    _debounce?.cancel();
    _requestSeq++;
    emit(DeliveryQuoteState(addressId: keepAddress ? state.addressId : null));
  }

  Future<void> _fetch({
    required int seq,
    required int sucursalId,
    required int addressId,
    required double subtotal,
  }) async {
    final result = await _quoteDelivery(
      sucursalId: sucursalId,
      direccionId: addressId,
      subtotal: subtotal,
    );
    // Respuesta vieja o ViewModel cerrado: se descarta sin tocar el estado.
    if (isClosed || seq != _requestSeq) return;
    switch (result) {
      case Success(:final value):
        emit(
          DeliveryQuoteState(
            status: DeliveryQuoteStatus.ready,
            addressId: addressId,
            sucursalId: sucursalId,
            subtotal: subtotal,
            quote: value,
          ),
        );
      case Failed(:final failure):
        emit(
          DeliveryQuoteState(
            status: DeliveryQuoteStatus.failure,
            addressId: addressId,
            sucursalId: sucursalId,
            subtotal: subtotal,
            error: failure,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
