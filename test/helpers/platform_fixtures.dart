import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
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
  int sucursales = 1,
}) => Restaurant(
  id: id,
  nombre: nombre,
  suspendido: suspendido,
  motivo: motivo,
  membership: membership,
  venceEn: venceEn,
  diasRestantes: dias,
  sucursalesTotal: sucursales,
);

/// Repositorio en memoria que anota las acciones.
class FakePlatformRepository implements PlatformRepository {
  List<Restaurant> restaurants = [];
  List<PlatformBranch> branches = [];
  Failure? failure;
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
    return _r(_find(id));
  }

  @override
  Future<Result<Restaurant>> setExpiry(int id, DateTime? date) async {
    calls.add('expiry$id:$date');
    return _r(_find(id));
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
}
