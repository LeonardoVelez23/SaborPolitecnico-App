import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum BiometricOfferStatus {
  /// Revisando si corresponde ofrecerlo.
  checking,

  /// Hay que preguntar "¿Activar el inicio con huella o rostro?".
  offer,

  /// Activando (pidiendo la huella y registrándola en el servidor).
  enabling,

  /// Activado.
  enabled,

  /// No se ofrece (o ya se respondió).
  none,
}

class BiometricOfferState extends Equatable {
  const BiometricOfferState({
    this.status = BiometricOfferStatus.checking,
    this.error,
  });

  final BiometricOfferStatus status;

  /// No se pudo activar (cancelar la huella no cuenta como error).
  final Failure? error;

  @override
  List<Object?> get props => [status, error];
}
