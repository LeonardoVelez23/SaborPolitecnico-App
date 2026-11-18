import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';

enum RegisterStatus { initial, submitting, success, failure }

/// Carga de la versión de los términos, necesaria para registrarse.
enum LegalVersionStatus { loading, ready, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.legalStatus = LegalVersionStatus.loading,
    this.legalVersion,
    this.acceptedTerms = false,
    this.error,
  });

  final RegisterStatus status;
  final LegalVersionStatus legalStatus;
  final String? legalVersion;
  final bool acceptedTerms;
  final Failure? error;

  bool get isSubmitting => status == RegisterStatus.submitting;

  RegisterState copyWith({
    RegisterStatus? status,
    LegalVersionStatus? legalStatus,
    String? Function()? legalVersion,
    bool? acceptedTerms,
    Failure? Function()? error,
  }) => RegisterState(
    status: status ?? this.status,
    legalStatus: legalStatus ?? this.legalStatus,
    legalVersion: legalVersion != null ? legalVersion() : this.legalVersion,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    legalStatus,
    legalVersion,
    acceptedTerms,
    error,
  ];
}
