import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/notifications/data/datasources/devices_remote_datasource.dart';
import 'package:sabor_politecnico/features/notifications/domain/repositories/devices_repository.dart';

class DevicesRepositoryImpl implements DevicesRepository {
  const DevicesRepositoryImpl(this._remote);

  final DevicesRemoteDataSource _remote;

  @override
  Future<Result<void>> register({
    required String token,
    required String platform,
  }) => _guard(() => _remote.register(token: token, platform: platform));

  @override
  Future<Result<void>> unregister(String token) =>
      _guard(() => _remote.unregister(token));

  Future<Result<void>> _guard(Future<void> Function() call) async {
    try {
      await call();
      return const Success(null);
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }
}
