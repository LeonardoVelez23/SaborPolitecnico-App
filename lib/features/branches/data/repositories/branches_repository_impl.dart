import 'package:sabor_politecnico/core/errors/exception_mapper.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branch_local_datasource.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branches_remote_datasource.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';

class BranchesRepositoryImpl implements BranchesRepository {
  const BranchesRepositoryImpl(this._remote, this._local);

  final BranchesRemoteDataSource _remote;
  final BranchLocalDataSource _local;

  @override
  Future<Result<List<Branch>>> getBranches() async {
    try {
      return Success(await _remote.getBranches());
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<Result<List<BranchRecommendation>>> recommendBranches(
    String query, {
    GeoPoint? location,
  }) async {
    try {
      return Success(
        await _remote.recommendBranches(query, location: location),
      );
    } on AppException catch (e) {
      return Failed(e.toFailure());
    }
  }

  @override
  Future<int?> getSavedBranchId() => _local.read();

  @override
  Future<void> saveBranchId(int id) => _local.save(id);
}
