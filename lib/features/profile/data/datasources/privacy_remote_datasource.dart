import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/profile/data/models/my_data_model.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/my_data.dart';

abstract interface class PrivacyRemoteDataSource {
  Future<MyData> getMyData();

  Future<void> deleteAccount(String password);

  /// Sin contraseña propia: `{id_token}` de menos de 5 minutos.
  Future<void> deleteAccountWithToken(String idToken);
}

class PrivacyRemoteDataSourceImpl implements PrivacyRemoteDataSource {
  const PrivacyRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<MyData> getMyData() async =>
      MyDataModel.fromJson(await _client.get('privacidad/mis-datos'));

  @override
  Future<void> deleteAccount(String password) =>
      _client.delete('privacidad/mi-cuenta', data: {'contrasenia': password});

  @override
  Future<void> deleteAccountWithToken(String idToken) =>
      _client.delete('privacidad/mi-cuenta', data: {'id_token': idToken});
}
