import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/tipo_cliente.dart';

enum RegisterStatus { initial, submitting, success, failure }

/// Carga de la versión de los términos, necesaria para registrarse.
enum LegalVersionStatus { loading, ready, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.legalStatus = LegalVersionStatus.loading,
    this.legalVersion,
    this.tipoCliente,
    this.acceptedTerms = false,
    this.error,
  });

  final RegisterStatus status;
  final LegalVersionStatus legalStatus;
  final String? legalVersion;
  final TipoCliente? tipoCliente;
  final bool acceptedTerms;
  final Failure? error;

  bool get isSubmitting => status == RegisterStatus.submitting;

  RegisterState copyWith({
    RegisterStatus? status,
    LegalVersionStatus? legalStatus,
    String? Function()? legalVersion,
    TipoCliente? Function()? tipoCliente,
    bool? acceptedTerms,
    Failure? Function()? error,
  }) => RegisterState(
    status: status ?? this.status,
    legalStatus: legalStatus ?? this.legalStatus,
    legalVersion: legalVersion != null ? legalVersion() : this.legalVersion,
    tipoCliente: tipoCliente != null ? tipoCliente() : this.tipoCliente,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    legalStatus,
    legalVersion,
    tipoCliente,
    acceptedTerms,
    error,
  ];
}
