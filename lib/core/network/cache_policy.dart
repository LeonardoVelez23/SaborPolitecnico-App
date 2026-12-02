import 'package:dio/dio.dart';

/// Política que decide si una petición HTTP se puede guardar y revalidar con
/// `ETag` en la caché local.
abstract interface class CachePolicy {
  bool isCacheable(RequestOptions options);
}

/// Permite solo peticiones `GET` cuya ruta (tras [apiPrefix]) coincide con
/// alguno de los patrones configurados en [allowedPatterns].
class RoutePatternCachePolicy implements CachePolicy {
  const RoutePatternCachePolicy(
    this.allowedPatterns, {
    this.apiPrefix = '/api/v1/',
  });

  final List<RegExp> allowedPatterns;
  final String apiPrefix;

  @override
  bool isCacheable(RequestOptions options) {
    if (options.method.toUpperCase() != 'GET') return false;
    var path = options.uri.path;
    final prefixIndex = path.indexOf(apiPrefix);
    if (prefixIndex != -1) {
      path = path.substring(prefixIndex + apiPrefix.length);
    }
    final normalized = path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .join('/');
    return allowedPatterns.any((pattern) => pattern.hasMatch(normalized));
  }
}

/// Rutas públicas del catálogo y textos legales que el backend marca con
/// `Cache-Control: no-cache` + `ETag`. Todo lo demás es `no-store`.
CachePolicy publicCatalogCachePolicy() => RoutePatternCachePolicy([
  RegExp(r'^legal(/[^/]+)?$'),
  RegExp(r'^sucursales(/\d+)?$'),
  RegExp(r'^categorias(/\d+)?$'),
  RegExp(r'^productos(/\d+)?$'),
]);
