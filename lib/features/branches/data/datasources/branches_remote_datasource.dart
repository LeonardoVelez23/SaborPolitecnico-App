import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

abstract interface class BranchesRemoteDataSource {
  Future<List<Branch>> getBranches();
}

class BranchesRemoteDataSourceImpl implements BranchesRemoteDataSource {
  const BranchesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Branch>> getBranches() async => BranchModel.listFromJson(
    await _client.get('sucursales', requiresAuth: false),
  );
}
