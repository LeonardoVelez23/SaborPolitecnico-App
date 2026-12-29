import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/data/datasources/deliveries_remote_datasource.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';

class DeliveriesRepositoryImpl implements DeliveriesRepository {
  const DeliveriesRepositoryImpl(this._remote);

  final DeliveriesRemoteDataSource _remote;

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<DeliveriesBoard>> getDeliveries() =>
      _guard(_remote.getDeliveries);

  @override
  Future<Result<void>> takeDelivery(int orderId) =>
      _guard(() => _remote.takeDelivery(orderId));

  @override
  Future<Result<void>> markOnTheWay(int orderId) =>
      _guard(() => _remote.markOnTheWay(orderId));

  @override
  Future<Result<void>> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  }) => _guard(
    () => _remote.completeDelivery(
      orderId,
      pickupCode: pickupCode,
      cashCollected: cashCollected,
    ),
  );
}
