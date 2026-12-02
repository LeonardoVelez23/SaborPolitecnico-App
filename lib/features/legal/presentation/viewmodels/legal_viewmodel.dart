import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_cached_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';

class LegalViewModel extends Cubit<LegalState> {
  LegalViewModel(this._getDocument, this.type, [this._getCachedDocument])
    : super(const LegalState());

  final GetLegalDocumentUseCase _getDocument;
  final GetCachedLegalDocumentUseCase? _getCachedDocument;
  final LegalDocumentType type;

  Future<void> load() async {
    final cached = _getCachedDocument == null
        ? null
        : await _getCachedDocument(type);
    if (isClosed) return;
    if (cached != null) {
      emit(LegalState(status: LegalStatus.ready, document: cached));
    } else {
      emit(const LegalState());
    }
    final result = await _getDocument(type);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(LegalState(status: LegalStatus.ready, document: value));
      case Failed(:final failure):
        if (state.document == null) {
          emit(LegalState(status: LegalStatus.failure, error: failure));
        }
    }
  }
}
