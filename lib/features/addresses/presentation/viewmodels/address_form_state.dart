import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';

class AddressFormState extends Equatable {
  const AddressFormState({
    this.errors = const {},
    this.busy = false,
    this.failure,
    this.saved,
  });

  final Map<AddressField, MessageCode> errors;
  final bool busy;
  final Failure? failure;
  final DeliveryAddress? saved;

  AddressFormState copyWith({
    Map<AddressField, MessageCode>? errors,
    bool? busy,
    Failure? Function()? failure,
    DeliveryAddress? Function()? saved,
  }) => AddressFormState(
    errors: errors ?? this.errors,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    saved: saved != null ? saved() : this.saved,
  );

  @override
  List<Object?> get props => [errors, busy, failure, saved];
}
