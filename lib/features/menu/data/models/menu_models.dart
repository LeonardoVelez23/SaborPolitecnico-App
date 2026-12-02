import 'package:sabor_politecnico/core/utils/image_url.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

/// Categoría de `GET /categorias`.
abstract final class CategoryModel {
  static Category fromJson(Map<String, dynamic> json) => Category(
    id: _int(json['id']),
    nombre: (json['nombre'] as String?)?.trim() ?? '',
  );
}

/// Producto de `GET /productos` (incluye `categoria: {id, nombre}`).
abstract final class ProductModel {
  static Product fromJson(Map<String, dynamic> json) {
    final categoria = json['categoria'];
    return Product(
      id: _int(json['id']),
      codigo: json['codigo'] as String? ?? '',
      nombre: (json['nombre'] as String?)?.trim() ?? '',
      descripcion: _optionalText(json['descripcion']),
      precio: _double(json['precio']),
      stock: _int(json['cantidad_disponible']),
      disponible: json['estado'] == 'disponible',
      categoriaId: _int(json['categoria_id']),
      sucursalId: json['sucursal_id'] is int
          ? json['sucursal_id'] as int
          : null,
      categoriaNombre: categoria is Map ? categoria['nombre'] as String? : null,
      imagenCodigo: json['imagen_codigo'] is String
          ? json['imagen_codigo'] as String
          : null,
      imageUrl: parseImageUrl(json['imagen_url']),
    );
  }
}

// La API envía números, pero se toleran textos ("2.50") por si acaso.
int _int(Object? v) => switch (v) {
  final int n => n,
  final num n => n.toInt(),
  final String s => int.tryParse(s) ?? 0,
  _ => 0,
};

double _double(Object? v) => switch (v) {
  final num n => n.toDouble(),
  final String s => double.tryParse(s) ?? 0,
  _ => 0,
};

String? _optionalText(Object? v) {
  final text = (v as String?)?.trim();
  return (text == null || text.isEmpty) ? null : text;
}
