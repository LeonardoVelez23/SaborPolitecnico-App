import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/staff_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/dining_table.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_order.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/staff_repository.dart';

class StaffRepositoryImpl implements StaffRepository {
  const StaffRepositoryImpl(this._remote);

  final StaffRemoteDataSource _remote;

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<List<StaffOrder>>> getOrders() => _guard(_remote.getOrders);

  @override
  Future<Result<List<StaffPayment>>> getPayments() =>
      _guard(_remote.getPayments);

  @override
  Future<Result<void>> updateOrder(int orderId, StaffOrderUpdate update) =>
      _guard(() => _remote.updateOrder(orderId, update));

  @override
  Future<Result<void>> registerPayment({
    required StaffOrder order,
    required StaffPaymentMethod method,
    required String? reference,
    required DateTime at,
  }) => _guard(
    () => _remote.registerPayment(
      order: order,
      method: method,
      reference: reference,
      at: at,
    ),
  );

  @override
  Future<Result<void>> approvePayment({
    required StaffPayment payment,
    required StaffPaymentMethod method,
    required String? reference,
  }) => _guard(
    () => _remote.approvePayment(
      payment: payment,
      method: method,
      reference: reference,
    ),
  );

  @override
  Future<Result<List<DiningTable>>> getTables(int sucursalId) =>
      _guard(() => _remote.getTables(sucursalId));

  @override
  Future<Result<void>> placeTableOrder({
    required int tableId,
    required Map<int, int> items,
  }) => _guard(() => _remote.placeTableOrder(tableId: tableId, items: items));
}
