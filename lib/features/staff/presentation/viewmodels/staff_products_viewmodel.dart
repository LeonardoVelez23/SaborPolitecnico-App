import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_catalog_rules.dart';
import 'package:sabor_politecnico/features/staff/domain/usecases/staff_catalog_usecases.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_state.dart';

/// Productos de la sucursal del personal con un interruptor «Disponible»
/// (RF-99). El cambio se ve al instante y se revierte si el servidor lo
/// rechaza.
class StaffProductsViewModel extends Cubit<StaffProductsState> {
  StaffProductsViewModel(
    this._getProducts,
    this._setAvailability, {
    required this.sucursalId,
  }) : super(const StaffProductsState());

  final GetStaffProductsUseCase _getProducts;
  final SetProductAvailabilityUseCase _setAvailability;
  final int sucursalId;

  bool _loading = false;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    final result = await _getProducts(sucursalId);
    _loading = false;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: StaffProductsStatus.ready,
            products: StaffCatalogRules.sorted(value),
            failure: () => null,
          ),
        );
      case Failed(:final failure):
        // Con datos ya cargados, una recarga fallida no los borra.
        if (state.status != StaffProductsStatus.ready) {
          emit(
            state.copyWith(
              status: StaffProductsStatus.failure,
              failure: () => failure,
            ),
          );
        }
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  /// Marca [product] como disponible o agotado. Cambia al instante y vuelve
  /// atrás si el servidor lo rechaza.
  Future<bool> setAvailable(
    StaffProduct product, {
    required bool available,
  }) async {
    if (state.busyIds.contains(product.id)) return false;
    emit(
      state.copyWith(
        products: _replace(product.id, available),
        busyIds: {...state.busyIds, product.id},
        actionFailure: () => null,
      ),
    );
    final result = await _setAvailability(product.id, available: available);
    if (isClosed) return false;
    final busy = {...state.busyIds}..remove(product.id);
    switch (result) {
      case Success():
        emit(state.copyWith(busyIds: busy));
        return true;
      case Failed(:final failure):
        emit(
          state.copyWith(
            products: _replace(product.id, !available),
            busyIds: busy,
            actionFailure: () => failure,
          ),
        );
        return false;
    }
  }

  void clearActionFailure() {
    if (state.actionFailure != null) {
      emit(state.copyWith(actionFailure: () => null));
    }
  }

  List<StaffProduct> _replace(int id, bool available) => [
    for (final p in state.products)
      if (p.id == id) p.copyWith(disponible: available) else p,
  ];
}
