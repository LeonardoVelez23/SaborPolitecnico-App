import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

enum LegalStatus { loading, ready, failure }

class LegalState extends Equatable {
  const LegalState({
    this.status = LegalStatus.loading,
    this.document,
    this.error,
  });

  final LegalStatus status;
  final LegalDocument? document;
  final Failure? error;

  @override
  List<Object?> get props => [status, document, error];
}
