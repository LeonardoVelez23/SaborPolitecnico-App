import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/usecases/get_my_payments_usecase.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_state.dart';

/// Historial "Mis pagos".
class PaymentsViewModel extends Cubit<PaymentsState> {
  PaymentsViewModel(this._getMyPayments) : super(const PaymentsState());

  final GetMyPaymentsUseCase _getMyPayments;

  Future<void> load() async {
    if (state.status == PaymentsStatus.failure) emit(const PaymentsState());
    final result = await _getMyPayments();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => PaymentsState(
        status: PaymentsStatus.ready,
        payments: value,
      ),
      Failed(:final failure) => PaymentsState(
        status: state.payments.isEmpty
            ? PaymentsStatus.failure
            : PaymentsStatus.ready,
        payments: state.payments,
        error: failure,
      ),
    });
  }
}
