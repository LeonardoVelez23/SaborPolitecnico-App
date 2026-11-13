import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';

class LegalViewModel extends Cubit<LegalState> {
  LegalViewModel(this._getDocument, this.type) : super(const LegalState());

  final GetLegalDocumentUseCase _getDocument;
  final LegalDocumentType type;

  Future<void> load() async {
    emit(const LegalState());
    final result = await _getDocument(type);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => LegalState(
        status: LegalStatus.ready,
        document: value,
      ),
      Failed(:final failure) => LegalState(
        status: LegalStatus.failure,
        errorMessage: failure.message,
      ),
    });
  }
}
