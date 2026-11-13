import 'package:equatable/equatable.dart';

/// Pasos: pedir el código al correo → escribir código y contraseña nueva →
/// listo.
enum RecoverStep { email, code, done }

class RecoverPasswordState extends Equatable {
  const RecoverPasswordState({
    this.step = RecoverStep.email,
    this.email = '',
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
  });

  final RecoverStep step;

  /// Correo al que se envió el código.
  final String email;
  final bool isLoading;
  final String? errorMessage;

  /// Aviso informativo (p. ej. "te enviamos un código nuevo").
  final String? infoMessage;

  RecoverPasswordState copyWith({
    RecoverStep? step,
    String? email,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? infoMessage,
  }) => RecoverPasswordState(
    step: step ?? this.step,
    email: email ?? this.email,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    infoMessage: infoMessage != null ? infoMessage() : this.infoMessage,
  );

  @override
  List<Object?> get props => [
    step,
    email,
    isLoading,
    errorMessage,
    infoMessage,
  ];
}
