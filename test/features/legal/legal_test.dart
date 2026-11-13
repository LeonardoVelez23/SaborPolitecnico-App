import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/data/models/legal_document_model.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';

class _MockGetDocument extends Mock implements GetLegalDocumentUseCase {}

const _document = LegalDocument(
  type: LegalDocumentType.terminos,
  titulo: 'Términos y condiciones de uso',
  version: '2026-11-13',
  secciones: [
    LegalSection(titulo: '1. Objeto', parrafos: ['Uno.', 'Dos.']),
  ],
);

void main() {
  setUpAll(() => registerFallbackValue(LegalDocumentType.terminos));

  group('LegalDocumentModel', () {
    test('lee la respuesta de GET /legal/:tipo', () {
      final document = LegalDocumentModel.fromJson({
        'tipo': 'terminos',
        'titulo': 'Términos y condiciones de uso',
        'version': '2026-11-13',
        'secciones': [
          {
            'titulo': '1. Objeto',
            'parrafos': ['Uno.', 'Dos.'],
          },
        ],
      });

      expect(document, _document);
    });

    test('un formato desconocido lanza ServerException', () {
      expect(
        () => LegalDocumentModel.fromJson({'tipo': 'otro'}),
        throwsA(isA<ServerException>()),
      );
    });
  });

  test('LegalDocumentType.tryParse', () {
    expect(
      LegalDocumentType.tryParse('privacidad'),
      LegalDocumentType.privacidad,
    );
    expect(LegalDocumentType.tryParse('otro'), isNull);
  });

  late _MockGetDocument getDocument;
  setUp(() => getDocument = _MockGetDocument());

  blocTest<LegalViewModel, LegalState>(
    'carga el documento',
    setUp: () => when(
      () => getDocument(any()),
    ).thenAnswer((_) async => const Success(_document)),
    build: () => LegalViewModel(getDocument, LegalDocumentType.terminos),
    act: (vm) => vm.load(),
    expect: () => [
      const LegalState(),
      const LegalState(status: LegalStatus.ready, document: _document),
    ],
  );

  blocTest<LegalViewModel, LegalState>(
    'muestra el error si falla',
    setUp: () => when(
      () => getDocument(any()),
    ).thenAnswer((_) async => const Failed(NetworkFailure('Sin conexión'))),
    build: () => LegalViewModel(getDocument, LegalDocumentType.privacidad),
    act: (vm) => vm.load(),
    expect: () => [
      const LegalState(),
      const LegalState(
        status: LegalStatus.failure,
        error: NetworkFailure('Sin conexión'),
      ),
    ],
  );
}
