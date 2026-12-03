import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';

enum RestaurantsStatus { loading, ready, failure }

class RestaurantsState extends Equatable {
  const RestaurantsState({
    this.status = RestaurantsStatus.loading,
    this.restaurants = const [],
    this.filter = RestaurantFilter.all,
    this.query = '',
    this.failure,
  });

  final RestaurantsStatus status;
  final List<Restaurant> restaurants;
  final RestaurantFilter filter;
  final String query;
  final Failure? failure;

  List<Restaurant> get visible =>
      visibleRestaurants(restaurants, filter: filter, query: query);

  MembershipSummary get summary => summarize(restaurants);

  RestaurantsState copyWith({
    RestaurantsStatus? status,
    List<Restaurant>? restaurants,
    RestaurantFilter? filter,
    String? query,
    Failure? failure,
  }) => RestaurantsState(
    status: status ?? this.status,
    restaurants: restaurants ?? this.restaurants,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, restaurants, filter, query, failure];
}
