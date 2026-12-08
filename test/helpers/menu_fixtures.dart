import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';

const almuerzos = Category(id: 1, nombre: 'Almuerzos');
const bebidas = Category(id: 2, nombre: 'Bebidas');

Product product({
  required int id,
  required String nombre,
  String? descripcion,
  int categoriaId = 1,
  double precio = 3.5,
  int stock = 20,
  bool disponible = true,
}) => Product(
  id: id,
  codigo: 'P$id',
  nombre: nombre,
  descripcion: descripcion,
  precio: precio,
  stock: stock,
  disponible: disponible,
  categoriaId: categoriaId,
);
