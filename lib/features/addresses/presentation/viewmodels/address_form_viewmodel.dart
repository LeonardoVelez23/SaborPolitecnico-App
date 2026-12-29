import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/create_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/update_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_state.dart';

/// Formulario de creación o edición de una dirección de entrega.
class AddressFormViewModel extends Cubit<AddressFormState> {
  AddressFormViewModel(this._create, this._update, {this.editingId})
    : super(const AddressFormState());

  final CreateAddressUseCase _create;
  final UpdateAddressUseCase _update;

  /// `null` al crear; id de la dirección al editar.
  final int? editingId;

  bool get isEditing => editingId != null;

  void edited(AddressField field) {
    if (!state.errors.containsKey(field) && state.failure == null) return;
    final next = Map<AddressField, dynamic>.from(state.errors)..remove(field);
    emit(state.copyWith(errors: next.cast(), failure: () => null));
  }

  Future<void> submit({
    required String alias,
    required String street,
    required GeoPoint? point,
    String? reference,
  }) async {
    if (state.busy) return;
    final errors = AddressRules.validateForm(
      alias: alias,
      street: street,
      reference: reference,
      point: point,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors, failure: () => null));
      return;
    }
    emit(state.copyWith(errors: const {}, busy: true, failure: () => null));
    final input = AddressInput(
      alias: alias.trim(),
      calle: street.trim(),
      referencia: AddressRules.cleanReference(reference),
      latitud: point!.latitude,
      longitud: point.longitude,
    );
    final result = editingId == null
        ? await _create(input)
        : await _update(editingId!, input);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(busy: false, saved: () => value));
      case Failed(:final failure):
        emit(state.copyWith(busy: false, failure: () => failure));
    }
  }
}
