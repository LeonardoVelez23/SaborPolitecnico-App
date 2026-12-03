import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';

/// Restaurantes y membresías de la plataforma (solo superadmin).
abstract interface class PlatformRepository {
  Future<Result<List<Restaurant>>> getRestaurants();

  Future<Result<Restaurant>> getRestaurant(int id);

  /// Sucursales del restaurante (`GET sucursales/gestion` filtrado).
  Future<Result<List<PlatformBranch>>> getBranches(int restaurantId);

  /// Suma [months] meses al vencimiento (`POST .../membresia/renovar`).
  Future<Result<Restaurant>> renew(int id, int months);

  /// Fija el vencimiento; `null` lo quita.
  Future<Result<Restaurant>> setExpiry(int id, DateTime? date);

  /// Suspende con un motivo opcional.
  Future<Result<Restaurant>> suspend(int id, {String? reason});

  Future<Result<Restaurant>> reactivate(int id);
}
