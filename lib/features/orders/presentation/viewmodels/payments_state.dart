import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';

enum PaymentsStatus { loading, ready, failure }

class PaymentsState extends Equatable {
  const PaymentsState({
    this.status = PaymentsStatus.loading,
    this.payments = const [],
    this.error,
  });

  final PaymentsStatus status;
  final List<PaymentRecord> payments;
  final Failure? error;

  @override
  List<Object?> get props => [status, payments, error];
}
