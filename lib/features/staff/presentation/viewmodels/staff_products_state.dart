import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_product.dart';
import 'package:sabor_politecnico/features/staff/domain/staff_catalog_rules.dart';

enum StaffProductsStatus { loading, ready, failure }

class StaffProductsState extends Equatable {
  const StaffProductsState({
    this.status = StaffProductsStatus.loading,
    this.products = const [],
    this.query = '',
    this.failure,
    this.busyIds = const {},
    this.actionFailure,
  });

  final StaffProductsStatus status;

  /// Todos los productos, en el orden de la última carga (agotados arriba).
  final List<StaffProduct> products;
  final String query;

  /// Error de la carga (sin datos que mostrar).
  final Failure? failure;

  /// Productos con un cambio en curso (su interruptor se desactiva).
  final Set<int> busyIds;

  /// Error del último cambio, para avisarlo.
  final Failure? actionFailure;

  /// Los que coinciden con la búsqueda.
  List<StaffProduct> get visible => StaffCatalogRules.filtered(products, query);

  StaffProductsState copyWith({
    StaffProductsStatus? status,
    List<StaffProduct>? products,
    String? query,
    Failure? Function()? failure,
    Set<int>? busyIds,
    Failure? Function()? actionFailure,
  }) => StaffProductsState(
    status: status ?? this.status,
    products: products ?? this.products,
    query: query ?? this.query,
    failure: failure != null ? failure() : this.failure,
    busyIds: busyIds ?? this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    products,
    query,
    failure,
    busyIds,
    actionFailure,
  ];
}
