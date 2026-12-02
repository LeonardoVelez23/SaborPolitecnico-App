import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/restaurant_status.dart';

class RestaurantStatusState extends Equatable {
  const RestaurantStatusState({this.status});

  /// `null`: aún no se sabe, no aplica o no se pudo consultar (sin aviso).
  final RestaurantStatus? status;

  bool get suspended => status?.suspendido ?? false;

  @override
  List<Object?> get props => [status];
}
