import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';

enum AddressesStatus { loading, ready, failure }

class AddressesState extends Equatable {
  const AddressesState({
    this.status = AddressesStatus.loading,
    this.addresses = const [],
    this.error,
    this.deletingId,
    this.actionError,
  });

  final AddressesStatus status;
  final List<DeliveryAddress> addresses;
  final Failure? error;

  /// Id de la dirección que se está borrando; `null` si no hay borrado activo.
  final int? deletingId;

  /// Error al borrar una dirección (se muestra como aviso temporal).
  final Failure? actionError;

  bool get reachedLimit => addresses.length >= AddressRules.maxAddresses;

  bool get canAdd => !reachedLimit;

  DeliveryAddress? byId(int id) =>
      addresses.where((a) => a.id == id).firstOrNull;

  AddressesState copyWith({
    AddressesStatus? status,
    List<DeliveryAddress>? addresses,
    Failure? Function()? error,
    int? Function()? deletingId,
    Failure? Function()? actionError,
  }) => AddressesState(
    status: status ?? this.status,
    addresses: addresses ?? this.addresses,
    error: error != null ? error() : this.error,
    deletingId: deletingId != null ? deletingId() : this.deletingId,
    actionError: actionError != null ? actionError() : this.actionError,
  );

  @override
  List<Object?> get props => [
    status,
    addresses,
    error,
    deletingId,
    actionError,
  ];
}
