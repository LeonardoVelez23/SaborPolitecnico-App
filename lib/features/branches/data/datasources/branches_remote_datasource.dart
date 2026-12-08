import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_recommendation_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_recommendation.dart';

abstract interface class BranchesRemoteDataSource {
  Future<List<Branch>> getBranches();

  Future<List<BranchRecommendation>> recommendBranches(
    String query, {
    GeoPoint? location,
  });
}

class BranchesRemoteDataSourceImpl implements BranchesRemoteDataSource {
  const BranchesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Branch>> getBranches() async => BranchModel.listFromJson(
    await _client.get('sucursales', requiresAuth: false),
  );

  @override
  Future<List<BranchRecommendation>> recommendBranches(
    String query, {
    GeoPoint? location,
  }) async => BranchRecommendationModel.listFromJson(
    await _client.get(
      'sucursales/recomendadas',
      queryParameters: {
        'q': query,
        if (location != null) ...{
          'lat': location.latitude,
          'lng': location.longitude,
        },
      },
      requiresAuth: false,
    ),
  );
}
