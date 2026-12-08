import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/payment_record.dart';
import 'package:sabor_politecnico/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remote);

  final OrdersRemoteDataSource _remote;

  @override
  Future<Result<List<Order>>> getMyOrders() async {
    try {
      return Success(await _remote.getMyOrders());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<Uri>> startCardPayment(int orderId) async {
    try {
      return Success(await _remote.startCardPayment(orderId));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<List<PaymentRecord>>> getMyPayments() async {
    try {
      return Success(await _remote.getMyPayments());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<int>> rateOrder(int orderId, int stars) async {
    try {
      return Success(await _remote.rateOrder(orderId, stars));
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
