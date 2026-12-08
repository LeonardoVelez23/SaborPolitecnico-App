/// Contrato de dominio para almacenar y leer favoritos locales del dispositivo
/// (productos y sucursales).
///
/// Las claves pertenecen al teléfono y no se borran al cerrar sesión.
abstract interface class FavoritesRepository {
  Future<Set<int>> getFavoriteProducts();
  Future<void> saveFavoriteProducts(Set<int> ids);

  Future<Set<int>> getFavoriteBranches();
  Future<void> saveFavoriteBranches(Set<int> ids);
}
