import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

/// Une el menú con el carrito: proyecta [Product] a lo que el carrito necesita
/// sin que los features se importen entre sí.
CartProduct toCartProduct(Product product) => CartProduct(
  id: product.id,
  nombre: product.nombre,
  precio: product.precio,
  stock: product.stock,
  imagenCodigo: product.imagenCodigo,
  imageUrl: product.imageUrl,
  sucursalId: product.sucursalId,
);
