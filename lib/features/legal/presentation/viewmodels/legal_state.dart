import 'package:equatable/equatable.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

enum LegalStatus { loading, ready, failure }

class LegalState extends Equatable {
  const LegalState({
    this.status = LegalStatus.loading,
    this.document,
    this.errorMessage,
  });

  final LegalStatus status;
  final LegalDocument? document;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, document, errorMessage];
}
