import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

Restaurant restaurant(
  int id, {
  String nombre = 'Sabor',
  MembershipStatus membership = MembershipStatus.alDia,
  DateTime? venceEn,
  int? dias,
  bool suspendido = false,
  String? motivo,
  SuspensionOrigin? origen,
  int sucursales = 1,
}) => Restaurant(
  id: id,
  nombre: nombre,
  suspendido: suspendido,
  motivo: motivo,
  suspensionOrigin: origen,
  membership: membership,
  venceEn: venceEn,
  diasRestantes: dias,
  sucursalesTotal: sucursales,
);

/// Repositorio en memoria que anota las acciones.
class FakePlatformRepository implements PlatformRepository {
  List<Restaurant> restaurants = [];
  List<PlatformBranch> branches = [];
  List<RestaurantAdmin> admins = [];

  /// Cuando es no nulo, solo `getAdmins` falla con este error.
  Failure? adminsFailure;
  Failure? failure;

  /// Si no es nulo, lo que devuelven `renew` y `setExpiry` (estado nuevo).
  Restaurant? afterMembershipChange;
  final inputs = <Object>[];
  final calls = <String>[];

  Result<T> _r<T>(T value) =>
      failure == null ? Success(value) : Failed(failure!);

  Restaurant _find(int id) => restaurants.firstWhere((r) => r.id == id);

  @override
  Future<Result<List<Restaurant>>> getRestaurants() async {
    calls.add('list');
    return _r(restaurants);
  }

  @override
  Future<Result<Restaurant>> getRestaurant(int id) async {
    calls.add('get$id');
    return _r(_find(id));
  }

  @override
  Future<Result<List<PlatformBranch>>> getBranches(int restaurantId) async {
    calls.add('branches$restaurantId');
    return _r(branches.where((b) => b.restauranteId == restaurantId).toList());
  }

  @override
  Future<Result<Restaurant>> renew(int id, int months) async {
    calls.add('renew$id:$months');
    return _r(afterMembershipChange ?? _find(id));
  }

  @override
  Future<Result<Restaurant>> setExpiry(int id, DateTime? date) async {
    calls.add('expiry$id:$date');
    return _r(afterMembershipChange ?? _find(id));
  }

  @override
  Future<Result<Restaurant>> suspend(int id, {String? reason}) async {
    calls.add('suspend$id:$reason');
    return _r(_find(id));
  }

  @override
  Future<Result<Restaurant>> reactivate(int id) async {
    calls.add('reactivate$id');
    return _r(_find(id));
  }

  @override
  Future<Result<Restaurant>> createRestaurant(RestaurantInput input) async {
    calls.add('createRestaurant');
    inputs.add(input);
    return _r(restaurant(99, nombre: input.nombre));
  }

  @override
  Future<Result<Restaurant>> updateRestaurant(
    int id,
    RestaurantInput input,
  ) async {
    calls.add('updateRestaurant$id');
    inputs.add(input);
    return _r(restaurant(id, nombre: input.nombre));
  }

  @override
  Future<Result<PlatformBranch>> createBranch(BranchInput input) async {
    calls.add('createBranch');
    inputs.add(input);
    return _r(
      PlatformBranch(
        id: 77,
        restauranteId: input.restauranteId,
        nombre: input.nombre,
        direccion: input.direccion,
        activa: true,
      ),
    );
  }

  @override
  Future<Result<RestaurantAdmin>> createAdmin(
    RestaurantAdminInput input,
  ) async {
    calls.add('createAdmin');
    inputs.add(input);
    return _r(
      RestaurantAdmin(
        id: 55,
        restauranteId: input.restauranteId,
        nombres: input.nombres,
        apellidos: input.apellidos,
        correo: input.correo,
      ),
    );
  }

  @override
  Future<Result<List<RestaurantAdmin>>> getAdmins(int restaurantId) async {
    calls.add('admins$restaurantId');
    if (adminsFailure != null) return Failed(adminsFailure!);
    return _r(admins.where((a) => a.restauranteId == restaurantId).toList());
  }
}
