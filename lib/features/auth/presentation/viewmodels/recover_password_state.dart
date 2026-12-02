import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

/// Pasos: pedir el código al correo → escribir código y contraseña nueva →
/// listo.
enum RecoverStep { email, code, done }

class RecoverPasswordState extends Equatable {
  const RecoverPasswordState({
    this.step = RecoverStep.email,
    this.email = '',
    this.isLoading = false,
    this.error,
    this.codeSent = false,
  });

  final RecoverStep step;

  /// Correo al que se envió el código.
  final String email;
  final bool isLoading;
  final Failure? error;

  /// Se acaba de enviar un código: la vista muestra el aviso.
  final bool codeSent;

  RecoverPasswordState copyWith({
    RecoverStep? step,
    String? email,
    bool? isLoading,
    Failure? Function()? error,
    bool? codeSent,
  }) => RecoverPasswordState(
    step: step ?? this.step,
    email: email ?? this.email,
    isLoading: isLoading ?? this.isLoading,
    error: error != null ? error() : this.error,
    codeSent: codeSent ?? this.codeSent,
  );

  @override
  List<Object?> get props => [step, email, isLoading, error, codeSent];
}
