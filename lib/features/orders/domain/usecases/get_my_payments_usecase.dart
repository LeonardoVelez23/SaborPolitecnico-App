import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';

/// Mis pagos: los pagos del cliente, del más reciente al más antiguo.
class GetMyPaymentsUseCase {
  const GetMyPaymentsUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Result<List<PaymentRecord>>> call() => _repository.getMyPayments();
}
