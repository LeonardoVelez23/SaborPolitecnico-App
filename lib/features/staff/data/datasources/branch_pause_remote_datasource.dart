import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/staff/data/models/branch_pause_model.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';

abstract interface class BranchPauseRemoteDataSource {
  Future<BranchPause> get(int sucursalId);

  Future<void> pause(int sucursalId, int minutes, {String? reason});

  Future<void> resume(int sucursalId);
}

class BranchPauseRemoteDataSourceImpl implements BranchPauseRemoteDataSource {
  const BranchPauseRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<BranchPause> get(int sucursalId) async =>
      BranchPauseModel.fromJson(await _client.get('sucursales/$sucursalId'));

  @override
  Future<void> pause(int sucursalId, int minutes, {String? reason}) =>
      _client.put(
        'sucursales/$sucursalId/pausa',
        data: {'minutos': minutes, 'motivo': ?reason},
      );

  @override
  Future<void> resume(int sucursalId) =>
      _client.delete('sucursales/$sucursalId/pausa');
}
