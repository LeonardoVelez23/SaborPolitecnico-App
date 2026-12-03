import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/features/platform/data/models/platform_bodies.dart';
import 'package:sabor_politecnico/features/platform/data/models/restaurant_admin_model.dart';
import 'package:sabor_politecnico/features/platform/data/models/restaurant_model.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';

abstract interface class PlatformRemoteDataSource {
  Future<List<Restaurant>> getRestaurants();

  Future<Restaurant> getRestaurant(int id);

  Future<List<PlatformBranch>> getBranches(int restaurantId);

  Future<Restaurant> renew(int id, int months);

  Future<void> setExpiry(int id, DateTime? date);

  Future<void> setState(int id, {required bool suspended, String? reason});

  Future<Restaurant> createRestaurant(RestaurantInput input);

  Future<Restaurant> updateRestaurant(int id, RestaurantInput input);

  Future<PlatformBranch> createBranch(BranchInput input);

  Future<RestaurantAdmin> createAdmin(RestaurantAdminInput input);

  Future<List<RestaurantAdmin>> getAdmins(int restaurantId);
}

class PlatformRemoteDataSourceImpl implements PlatformRemoteDataSource {
  const PlatformRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<Restaurant>> getRestaurants() async =>
      RestaurantModel.listFromJson(await _client.get('restaurantes'));

  @override
  Future<Restaurant> getRestaurant(int id) async =>
      RestaurantModel.fromJson(await _client.get('restaurantes/$id'));

  @override
  Future<List<PlatformBranch>> getBranches(int restaurantId) async {
    final all = PlatformBranchModel.listFromJson(
      await _client.get('sucursales/gestion'),
    );
    return all.where((b) => b.restauranteId == restaurantId).toList();
  }

  @override
  Future<Restaurant> renew(int id, int months) async =>
      RestaurantModel.fromJson(
        await _client.post(
          'restaurantes/$id/membresia/renovar',
          data: {'meses': months},
        ),
      );

  @override
  Future<void> setExpiry(int id, DateTime? date) => _client.put(
    'restaurantes/$id',
    data: {'membresia_vence_en': date == null ? null : apiDate(date)},
  );

  @override
  Future<void> setState(int id, {required bool suspended, String? reason}) =>
      _client.put(
        'restaurantes/$id',
        data: {
          'estado': suspended ? 'suspendido' : 'activo',
          if (suspended && reason != null) 'motivo_suspension': reason,
        },
      );

  @override
  Future<Restaurant> createRestaurant(RestaurantInput input) async =>
      RestaurantModel.fromJson(
        await _client.post('restaurantes', data: PlatformBodies.create(input)),
      );

  @override
  Future<Restaurant> updateRestaurant(int id, RestaurantInput input) async =>
      RestaurantModel.fromJson(
        await _client.put(
          'restaurantes/$id',
          data: PlatformBodies.update(input),
        ),
      );

  @override
  Future<PlatformBranch> createBranch(BranchInput input) async =>
      PlatformBranchModel.fromJson(
        await _client.post('sucursales', data: PlatformBodies.branch(input)),
      );

  @override
  Future<RestaurantAdmin> createAdmin(RestaurantAdminInput input) async =>
      RestaurantAdminModel.fromJson(
        await _client.post('empleados', data: PlatformBodies.admin(input)),
      );

  @override
  Future<List<RestaurantAdmin>> getAdmins(int restaurantId) async =>
      RestaurantAdminModel.listFromJson(
        await _client.get('empleados'),
        restaurantId: restaurantId,
      );
}
