import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/data/datasources/platform_remote_datasource.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

class PlatformRepositoryImpl implements PlatformRepository {
  const PlatformRepositoryImpl(this._remote);

  final PlatformRemoteDataSource _remote;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<List<Restaurant>>> getRestaurants() =>
      _guard(_remote.getRestaurants);

  @override
  Future<Result<Restaurant>> getRestaurant(int id) =>
      _guard(() => _remote.getRestaurant(id));

  @override
  Future<Result<List<PlatformBranch>>> getBranches(int restaurantId) =>
      _guard(() => _remote.getBranches(restaurantId));

  @override
  Future<Result<Restaurant>> renew(int id, int months) =>
      _guard(() => _remote.renew(id, months));

  @override
  Future<Result<Restaurant>> setExpiry(int id, DateTime? date) =>
      _guard(() async {
        await _remote.setExpiry(id, date);
        return _remote.getRestaurant(id);
      });

  @override
  Future<Result<Restaurant>> suspend(int id, {String? reason}) =>
      _guard(() async {
        await _remote.setState(id, suspended: true, reason: reason);
        return _remote.getRestaurant(id);
      });

  @override
  Future<Result<Restaurant>> reactivate(int id) => _guard(() async {
    await _remote.setState(id, suspended: false);
    return _remote.getRestaurant(id);
  });

  @override
  Future<Result<Restaurant>> createRestaurant(RestaurantInput input) =>
      _guard(() => _remote.createRestaurant(input));

  @override
  Future<Result<Restaurant>> updateRestaurant(int id, RestaurantInput input) =>
      _guard(() => _remote.updateRestaurant(id, input));

  @override
  Future<Result<PlatformBranch>> createBranch(BranchInput input) =>
      _guard(() => _remote.createBranch(input));

  @override
  Future<Result<RestaurantAdmin>> createAdmin(RestaurantAdminInput input) =>
      _guard(() => _remote.createAdmin(input));

  @override
  Future<Result<List<RestaurantAdmin>>> getAdmins(int restaurantId) =>
      _guard(() => _remote.getAdmins(restaurantId));
}
