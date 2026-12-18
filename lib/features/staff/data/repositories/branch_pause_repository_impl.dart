import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/staff/data/datasources/branch_pause_remote_datasource.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';
import 'package:sabor_politecnico/features/staff/domain/repositories/branch_pause_repository.dart';

class BranchPauseRepositoryImpl implements BranchPauseRepository {
  const BranchPauseRepositoryImpl(this._remote);

  final BranchPauseRemoteDataSource _remote;

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<BranchPause>> get(int sucursalId) =>
      _guard(() => _remote.get(sucursalId));

  @override
  Future<Result<void>> pause(int sucursalId, int minutes, {String? reason}) =>
      _guard(() => _remote.pause(sucursalId, minutes, reason: reason));

  @override
  Future<Result<void>> resume(int sucursalId) =>
      _guard(() => _remote.resume(sucursalId));
}
