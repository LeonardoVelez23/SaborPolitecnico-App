import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';

/// Lee el carrito guardado en el servidor (RF-13), con el precio y el stock
/// vigentes de cada producto.
class LoadCartUseCase {
  const LoadCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<Cart>> call() => _repository.loadCart();
}

/// Guarda el carrito en el servidor para que no se pierda al cerrar la app.
class SaveCartUseCase {
  const SaveCartUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<void>> call(Cart cart) => _repository.saveCart(cart);
}
