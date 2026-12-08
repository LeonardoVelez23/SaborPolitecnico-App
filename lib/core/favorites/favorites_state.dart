import 'package:equatable/equatable.dart';

/// Estado de favoritos locales del dispositivo (productos y sucursales).
class FavoritesState extends Equatable {
  const FavoritesState({
    this.productIds = const <int>{},
    this.branchIds = const <int>{},
    this.loaded = false,
  });

  final Set<int> productIds;
  final Set<int> branchIds;
  final bool loaded;

  bool isProductFavorite(int id) => productIds.contains(id);

  bool isBranchFavorite(int id) => branchIds.contains(id);

  FavoritesState copyWith({
    Set<int>? productIds,
    Set<int>? branchIds,
    bool? loaded,
  }) => FavoritesState(
    productIds: productIds ?? this.productIds,
    branchIds: branchIds ?? this.branchIds,
    loaded: loaded ?? this.loaded,
  );

  @override
  List<Object?> get props => [productIds, branchIds, loaded];
}
