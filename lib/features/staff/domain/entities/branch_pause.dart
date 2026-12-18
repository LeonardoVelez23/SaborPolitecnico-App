import 'package:equatable/equatable.dart';

/// Pausa de pedidos en línea de la sucursal (RF-100): hasta [until] los
/// clientes no pueden pedir. Una pausa que ya pasó cuenta como sin pausa.
class BranchPause extends Equatable {
  const BranchPause({this.until, this.reason});

  /// Sin pausa.
  static const none = BranchPause();

  /// Duraciones que ofrece la app, en minutos (las acepta el servidor).
  static const minuteOptions = [10, 20, 30, 60];

  /// Largo máximo del motivo.
  static const maxReasonLength = 80;

  final DateTime? until;
  final String? reason;

  /// Sigue vigente en el instante [now].
  bool isActiveAt(DateTime now) => until != null && now.isBefore(until!);

  /// La duración es una de las ofrecidas.
  static bool isValidMinutes(int minutes) => minuteOptions.contains(minutes);

  @override
  List<Object?> get props => [until, reason];
}
