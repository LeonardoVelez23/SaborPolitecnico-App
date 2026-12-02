import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/legal/data/datasources/legal_remote_datasource.dart';
import 'package:sabor_politecnico/features/legal/data/models/legal_document_model.dart';
import 'package:sabor_politecnico/features/legal/data/repositories/legal_repository_impl.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_cached_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/domain/usecases/get_legal_document_usecase.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_state.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

class _MockGetDocument extends Mock implements GetLegalDocumentUseCase {}

class _MockGetCachedDocument extends Mock
    implements GetCachedLegalDocumentUseCase {}

class _LegalAdapter implements HttpClientAdapter {
  _LegalAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object body, {int status = 200, String? etag}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        if (etag != null) 'etag': [etag],
      },
    );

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

  group('getVersion', () {
    test('lee data.version de GET /legal', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {'version': '2026-11-13', 'documentos': []},
        },
      );

      final result = await LegalRepositoryImpl(
        LegalRemoteDataSourceImpl(apiClientWith(adapter)),
      ).getVersion();

      expect((result as Success<String>).value, '2026-11-13');
      expect(adapter.lastRequest!.path, 'legal');
    });

    test('sin versión devuelve Failed con ServerFailure', () async {
      final adapter = StubAdapter(body: {'success': true, 'data': {}});

      final result = await LegalRepositoryImpl(
        LegalRemoteDataSourceImpl(apiClientWith(adapter)),
      ).getVersion();

      expect((result as Failed<String>).failure, isA<ServerFailure>());
    });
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

  group('caché y revalidación por versión', () {
    Map<String, dynamic> docJson(String version, String texto) => {
      'success': true,
      'data': {
        'tipo': 'terminos',
        'titulo': 'Términos y condiciones de uso',
        'version': version,
        'secciones': [
          {
            'titulo': '1. Objeto',
            'parrafos': [texto],
          },
        ],
      },
    };

    test(
      'con versión vigente usa la caché sin volver a pedir el documento',
      () async {
        final store = MemoryHttpCacheStore();
        var version = '2026-11-16';
        final adapter = _LegalAdapter((options) async {
          if (options.path == 'legal') {
            if (options.headers['If-None-Match'] == 'W/"$version"') {
              return ResponseBody.fromString('', 304);
            }
            return _jsonResponse({
              'success': true,
              'data': {'version': version},
            }, etag: 'W/"$version"');
          }
          return _jsonResponse(
            docJson(version, 'Texto v1'),
            etag: 'W/"doc-$version"',
          );
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
          ..httpClientAdapter = adapter
          ..interceptors.add(
            HttpCacheInterceptor(store, publicCatalogCachePolicy()),
          );
        final repo = LegalRepositoryImpl(
          LegalRemoteDataSourceImpl(ApiClient(dio, cacheStore: store)),
        );

        final first = await repo.getDocument(LegalDocumentType.terminos);
        expect((first as Success<LegalDocument>).value.version, '2026-11-16');
        expect(adapter.requests.map((r) => r.path), ['legal/terminos']);

        // Segunda lectura: solo revalida `GET legal`; al coincidir versión no
        // descarga de nuevo `legal/terminos`.
        final second = await repo.getDocument(LegalDocumentType.terminos);
        expect((second as Success<LegalDocument>).value.version, '2026-11-16');
        expect(adapter.requests.map((r) => r.path), [
          'legal/terminos',
          'legal',
        ]);

        // Tercera lectura con la misma versión: `GET legal` recibe 304.
        final third = await repo.getDocument(LegalDocumentType.terminos);
        expect((third as Success<LegalDocument>).value.version, '2026-11-16');
        expect(
          adapter.requests.last.headers['If-None-Match'],
          'W/"2026-11-16"',
        );
        expect(adapter.requests.map((r) => r.path), [
          'legal/terminos',
          'legal',
          'legal',
        ]);

        // Cambia la versión en el servidor: descarga el texto nuevo.
        version = '2026-12-02';
        final fourth = await repo.getDocument(LegalDocumentType.terminos);
        expect((fourth as Success<LegalDocument>).value.version, '2026-12-02');
        expect(adapter.requests.map((r) => r.path), [
          'legal/terminos',
          'legal',
          'legal',
          'legal',
          'legal/terminos',
        ]);
      },
    );

    test('sin red mantiene el documento guardado en caché', () async {
      final store = MemoryHttpCacheStore();
      var offline = false;
      final adapter = _LegalAdapter((options) async {
        if (offline) throw const SocketException('sin red');
        return _jsonResponse(
          docJson('2026-11-16', 'Texto guardado'),
          etag: 'W/"doc-1"',
        );
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
        ..httpClientAdapter = adapter
        ..interceptors.add(
          HttpCacheInterceptor(store, publicCatalogCachePolicy()),
        );
      final repo = LegalRepositoryImpl(
        LegalRemoteDataSourceImpl(ApiClient(dio, cacheStore: store)),
      );

      await repo.getDocument(LegalDocumentType.terminos);
      offline = true;
      final fromCache = await repo.getDocument(LegalDocumentType.terminos);
      expect((fromCache as Success<LegalDocument>).value.version, '2026-11-16');
    });

    test(
      'LegalViewModel muestra primero la caché y actualiza si cambió la versión',
      () async {
        final getCached = _MockGetCachedDocument();
        const updated = LegalDocument(
          type: LegalDocumentType.terminos,
          titulo: 'Términos y condiciones de uso',
          version: '2026-12-02',
          secciones: [
            LegalSection(titulo: '1. Objeto', parrafos: ['Actualizado.']),
          ],
        );
        final completer = Completer<Result<LegalDocument>>();
        when(
          () => getCached(LegalDocumentType.terminos),
        ).thenAnswer((_) async => _document);
        when(
          () => getDocument(LegalDocumentType.terminos),
        ).thenAnswer((_) => completer.future);

        final vm = LegalViewModel(
          getDocument,
          LegalDocumentType.terminos,
          getCached,
        );
        final loadFuture = vm.load();
        await pumpEventQueue();

        // Antes de terminar la revalidación ya muestra el texto desde la caché.
        expect(vm.state.status, LegalStatus.ready);
        expect(vm.state.document, _document);

        completer.complete(const Success(updated));
        await loadFuture;

        expect(vm.state.status, LegalStatus.ready);
        expect(vm.state.document, updated);
        await vm.close();
      },
    );
  });
}
