import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/take_order_product.dart';

enum TakeOrderStatus { loading, ready, failure, submitting, placed }

class TakeOrderState extends Equatable {
  const TakeOrderState({
    this.status = TakeOrderStatus.loading,
    this.products = const [],
    this.quantities = const {},
    this.failure,
  });

  final TakeOrderStatus status;
  final List<TakeOrderProduct> products;

  /// Producto → unidades de la ronda.
  final Map<int, int> quantities;

  /// Error de la carga del menú o del envío.
  final Failure? failure;

  int quantityOf(int productId) => quantities[productId] ?? 0;

  int get units => quantities.values.fold(0, (sum, q) => sum + q);

  /// Total estimado; el definitivo lo calcula el servidor (RN-07).
  double get total =>
      products.fold(0, (sum, p) => sum + p.precio * quantityOf(p.id));

  TakeOrderState copyWith({
    TakeOrderStatus? status,
    List<TakeOrderProduct>? products,
    Map<int, int>? quantities,
    Failure? Function()? failure,
  }) => TakeOrderState(
    status: status ?? this.status,
    products: products ?? this.products,
    quantities: quantities ?? this.quantities,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, products, quantities, failure];
}
