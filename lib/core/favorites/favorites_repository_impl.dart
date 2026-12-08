import 'dart:convert';

import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository.dart';

/// Implementación local de [FavoritesRepository] sobre [KeyValueStore].
///
/// Guarda listas de IDs en JSON bajo [productsKey] y [branchesKey]. Ante JSON
/// corrupto o inesperado devuelve un conjunto vacío para no afectar la app.
class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._store);

  static const productsKey = 'favoritos_productos';
  static const branchesKey = 'favoritos_sucursales';

  final KeyValueStore _store;

  @override
  Future<Set<int>> getFavoriteProducts() => _readIds(productsKey);

  @override
  Future<void> saveFavoriteProducts(Set<int> ids) =>
      _writeIds(productsKey, ids);

  @override
  Future<Set<int>> getFavoriteBranches() => _readIds(branchesKey);

  @override
  Future<void> saveFavoriteBranches(Set<int> ids) =>
      _writeIds(branchesKey, ids);

  Future<Set<int>> _readIds(String key) async {
    final raw = await _store.read(key);
    if (raw == null || raw.isEmpty) return const <int>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <int>{};
      return {
        for (final item in decoded)
          if (item is int) item,
      };
    } on FormatException {
      return const <int>{};
    }
  }

  Future<void> _writeIds(String key, Set<int> ids) {
    final sorted = ids.toList()..sort();
    return _store.write(key, jsonEncode(sorted));
  }
}
