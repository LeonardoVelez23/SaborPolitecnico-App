import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/restaurant_status_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/restaurant_status_repository.dart';

class RestaurantStatusRepositoryImpl implements RestaurantStatusRepository {
  const RestaurantStatusRepositoryImpl(this._remote);

  final RestaurantStatusRemoteDataSource _remote;

  @override
  Future<Result<RestaurantStatus?>> getStatus() async {
    try {
      return Success(await _remote.getStatus());
    } on ServerException catch (e) {
      // 403 (cliente) y 404 (personal sin restaurante): no hay aviso.
      if (e.statusCode == 403 || e.statusCode == 404) {
        return const Success(null);
      }
      return Failed(e.toFailure());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
