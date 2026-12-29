import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/delete_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_state.dart';

/// Lista de direcciones de entrega del cliente (M14, fase 1).
/// Vive en el shell del cliente para mantenerse sincronizada entre Perfil y
/// Carrito sin acoplar ambos features.
class AddressesViewModel extends Cubit<AddressesState> {
  AddressesViewModel(this._getAddresses, this._deleteAddress)
    : super(const AddressesState());

  final GetAddressesUseCase _getAddresses;
  final DeleteAddressUseCase _deleteAddress;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.addresses.isEmpty) {
      emit(state.copyWith(status: AddressesStatus.loading, error: () => null));
    }
    final result = await _getAddresses();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AddressesStatus.ready,
            addresses: value,
            error: () => null,
          ),
        );
      case Failed(:final failure):
        if (state.addresses.isEmpty) {
          emit(
            state.copyWith(
              status: AddressesStatus.failure,
              error: () => failure,
            ),
          );
        } else {
          emit(state.copyWith(actionError: () => failure));
        }
    }
  }

  /// Inserta o actualiza en memoria tras guardar en el formulario, para que
  /// el cambio se vea de inmediato en Perfil y Carrito.
  void upsert(DeliveryAddress address) {
    final next = [...state.addresses];
    final index = next.indexWhere((a) => a.id == address.id);
    if (index >= 0) {
      next[index] = address;
    } else {
      next.add(address);
    }
    emit(
      state.copyWith(
        status: AddressesStatus.ready,
        addresses: next,
        error: () => null,
      ),
    );
  }

  /// Elimina una dirección; devuelve `true` si se borró en el servidor.
  Future<bool> delete(int id) async {
    if (state.deletingId != null) return false;
    emit(state.copyWith(deletingId: () => id, actionError: () => null));
    final result = await _deleteAddress(id);
    if (isClosed) return false;
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: AddressesStatus.ready,
            addresses: state.addresses.where((a) => a.id != id).toList(),
            deletingId: () => null,
          ),
        );
        return true;
      case Failed(:final failure):
        emit(
          state.copyWith(deletingId: () => null, actionError: () => failure),
        );
        return false;
    }
  }

  void clearActionError() => emit(state.copyWith(actionError: () => null));
}
