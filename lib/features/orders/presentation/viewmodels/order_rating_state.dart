import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

/// Estado de la tarjeta «¿Cómo estuvo tu pedido?».
class OrderRatingState extends Equatable {
  const OrderRatingState({
    this.selected,
    this.submitting = false,
    this.error,
    this.rated,
  });

  /// Estrellas elegidas (1 a 5); `null` hasta que toque una.
  final int? selected;
  final bool submitting;

  /// Error del último envío; la selección se conserva.
  final Failure? error;

  /// Estrellas ya guardadas por el servidor en esta sesión.
  final int? rated;

  bool get canSubmit => selected != null && !submitting && rated == null;

  OrderRatingState copyWith({
    int? selected,
    bool? submitting,
    Failure? Function()? error,
    int? rated,
  }) => OrderRatingState(
    selected: selected ?? this.selected,
    submitting: submitting ?? this.submitting,
    error: error != null ? error() : this.error,
    rated: rated ?? this.rated,
  );

  @override
  List<Object?> get props => [selected, submitting, error, rated];
}
