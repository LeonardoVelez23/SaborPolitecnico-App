import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/network/api_client.dart';
import 'package:sabor_politecnico/core/network/cache_policy.dart';
import 'package:sabor_politecnico/core/network/http_cache_interceptor.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';
import 'package:sabor_politecnico/features/menu/data/datasources/menu_remote_datasource.dart';
import 'package:sabor_politecnico/features/menu/data/repositories/menu_repository_impl.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';

import '../../helpers/biometric_fakes.dart';
import '../../helpers/branch_fixtures.dart';
import '../../helpers/fake_tile_provider.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/menu_fixtures.dart';
import '../../helpers/push_fakes.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

class _CatalogAdapter implements HttpClientAdapter {
  _CatalogAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

void _simulateBackgroundAndResume(WidgetTester tester) {
  for (final state in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  tearDown(sl.reset);

  group('Menú offline desde caché', () {
    test(
      'GetMenuUseCase marca fromOfflineCache sin red y lo limpia al revalidar con 304',
      () async {
        final store = MemoryHttpCacheStore();
        var offline = false;
        final adapter = _CatalogAdapter((options) async {
          if (offline) throw const SocketException('sin red');
          final etag = 'W/"${options.path}-v1"';
          if (options.headers['If-None-Match'] == etag) {
            return ResponseBody.fromString('', 304);
          }
          final data = options.path == 'categorias'
              ? [
                  {'id': 1, 'nombre': 'Almuerzos'},
                ]
              : [
                  {
                    'id': 7,
                    'nombre': 'Seco de pollo',
                    'precio': 3.5,
                    'cantidad_disponible': 5,
                    'estado': 'disponible',
                    'categoria_id': 1,
                  },
                ];
          return ResponseBody.fromString(
            jsonEncode({'success': true, 'data': data}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              'etag': [etag],
            },
          );
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1/'))
          ..httpClientAdapter = adapter
          ..interceptors.add(
            HttpCacheInterceptor(store, publicCatalogCachePolicy()),
          );
        final useCase = GetMenuUseCase(
          MenuRepositoryImpl(
            MenuRemoteDataSourceImpl(ApiClient(dio, cacheStore: store)),
          ),
        );

        final initial = (await useCase(1) as Success<Menu>).value;
        expect(initial.fromOfflineCache, isFalse);
        expect(initial.products.single.nombre, 'Seco de pollo');

        offline = true;
        final cached = (await useCase(1) as Success<Menu>).value;
        expect(cached.fromOfflineCache, isTrue);
        expect(cached.products.single.nombre, 'Seco de pollo');

        offline = false;
        final revalidated = (await useCase(1) as Success<Menu>).value;
        expect(revalidated.fromOfflineCache, isFalse);
      },
    );

    testWidgets(
      'muestra aviso y desactiva Agregar cuando el menú es de caché sin red',
      (tester) async {
        final getMenu = _MockGetMenu();
        var offline = true;
        when(() => getMenu(any())).thenAnswer(
          (_) async => Success(
            Menu(
              categories: const [almuerzos],
              products: [product(id: 7, nombre: 'Seco de pollo')],
              fromOfflineCache: offline,
            ),
          ),
        );

        configureDependencies(
          tokenStorage: FakeTokenStorage('jwt'),
          biometricAuthenticator: FakeBiometricAuthenticator(available: false),
          biometricStorage: FakeBiometricStorage(),
          mapTileProvider: FakeTileProvider.new,
        );
        sl
          ..unregister<BranchesRepository>()
          ..registerSingleton<BranchesRepository>(FakeBranchesRepository())
          ..unregister<GetMenuUseCase>()
          ..registerSingleton<GetMenuUseCase>(getMenu);

        await tester.pumpWidget(const SaborPolitecnicoApp());
        await sl<SessionCubit>().start('jwt');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Menú'));
        await tester.pumpAndSettle();

        expect(find.text('Seco de pollo'), findsOneWidget);
        expect(find.textContaining('menú guardado'), findsOneWidget);
        final offlineBtn = tester.widget<FilledButton>(
          find.byKey(const Key('add_to_cart_7')),
        );
        expect(offlineBtn.onPressed, isNull);

        // Al volver la red y reanudar la app, se revalida y permite pedir.
        offline = false;
        _simulateBackgroundAndResume(tester);
        await tester.pumpAndSettle();

        expect(find.textContaining('menú guardado'), findsNothing);
        final onlineBtn = tester.widget<FilledButton>(
          find.byKey(const Key('add_to_cart_7')),
        );
        expect(onlineBtn.onPressed, isNotNull);

        await sl<SessionCubit>().close();
      },
    );
  });

  group('actualización automática del catálogo y topic FCM en la app', () {
    Future<({FakePushMessaging push, _MockGetMenu getMenu})> startSession(
      WidgetTester tester, {
      required FakeBranchesRepository branches,
      String initialProductName = 'Seco de pollo',
    }) async {
      final push = FakePushMessaging();
      final getMenu = _MockGetMenu();
      when(() => getMenu(any())).thenAnswer(
        (_) async => Success(
          Menu(
            categories: const [almuerzos],
            products: [product(id: 7, nombre: initialProductName)],
          ),
        ),
      );
      configureDependencies(
        tokenStorage: FakeTokenStorage('jwt'),
        keyValueStore: MemoryKeyValueStore(),
        pushMessaging: push,
        biometricAuthenticator: FakeBiometricAuthenticator(available: false),
        biometricStorage: FakeBiometricStorage(),
        mapTileProvider: FakeTileProvider.new,
      );
      sl
        ..unregister<BranchesRepository>()
        ..registerSingleton<BranchesRepository>(branches)
        ..unregister<GetMenuUseCase>()
        ..registerSingleton<GetMenuUseCase>(getMenu);

      await tester.pumpWidget(const SaborPolitecnicoApp());
      await sl<SessionCubit>().start('jwt');
      await tester.pumpAndSettle();
      return (push: push, getMenu: getMenu);
    }

    testWidgets(
      'cambiar de sucursal cambia el topic y cerrar sesión no desuscribe',
      (tester) async {
        final ctx = await startSession(
          tester,
          branches: FakeBranchesRepository(
            branches: [principal, norte],
            savedId: 1,
          ),
        );

        expect(ctx.push.subscribedTopics, ['sucursal_1']);
        expect(ctx.push.unsubscribedTopics, isEmpty);

        final chooseNorte = find.byKey(const Key('location_choose_2'));
        await tester.ensureVisible(chooseNorte);
        await tester.pumpAndSettle();
        await tester.tap(chooseNorte);
        await tester.pumpAndSettle();

        expect(ctx.push.unsubscribedTopics, ['sucursal_1']);
        expect(ctx.push.subscribedTopics, ['sucursal_1', 'sucursal_2']);
        expect(ctx.push.activeTopics, {'sucursal_2'});

        // Cerrar sesión no desuscribe el topic del catálogo público.
        await sl<SessionCubit>().end();
        await tester.pumpAndSettle();
        expect(ctx.push.activeTopics, {'sucursal_2'});

        await sl<SessionCubit>().close();
      },
    );

    testWidgets(
      'mensaje FCM tipo catalogo recarga silenciosamente solo si es de la sucursal actual',
      (tester) async {
        final ctx = await startSession(
          tester,
          branches: FakeBranchesRepository(),
        );

        await tester.tap(find.text('Menú'));
        await tester.pumpAndSettle();
        expect(find.text('Seco de pollo'), findsOneWidget);
        verify(() => ctx.getMenu(1)).called(1);

        // Aviso de otra sucursal: ignorado.
        ctx.push.foreground.add(
          PushMessage.fromData({'tipo': 'catalogo', 'sucursal_id': '99'}),
        );
        await tester.pumpAndSettle();
        verifyNever(() => ctx.getMenu(99));
        verifyNoMoreInteractions(ctx.getMenu);
        expect(find.byType(SnackBar), findsNothing);

        // Aviso de la sucursal actual: recarga silenciosamente y sin SnackBar.
        when(() => ctx.getMenu(1)).thenAnswer(
          (_) async => Success(
            Menu(
              categories: const [almuerzos],
              products: [product(id: 7, nombre: 'Arroz marinero')],
            ),
          ),
        );
        ctx.push.foreground.add(
          PushMessage.fromData({'tipo': 'catalogo', 'sucursal_id': '1'}),
        );
        await tester.pumpAndSettle();

        verify(() => ctx.getMenu(1)).called(1);
        expect(find.text('Arroz marinero'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);

        await sl<SessionCubit>().close();
      },
    );

    testWidgets('volver la app a primer plano (resume) recarga el catálogo', (
      tester,
    ) async {
      final ctx = await startSession(
        tester,
        branches: FakeBranchesRepository(),
      );

      await tester.tap(find.text('Menú'));
      await tester.pumpAndSettle();
      verify(() => ctx.getMenu(1)).called(1);

      when(() => ctx.getMenu(1)).thenAnswer(
        (_) async => Success(
          Menu(
            categories: const [almuerzos],
            products: [product(id: 7, nombre: 'Ceviche mixto')],
          ),
        ),
      );

      _simulateBackgroundAndResume(tester);
      await tester.pumpAndSettle();

      verify(() => ctx.getMenu(1)).called(1);
      expect(find.text('Ceviche mixto'), findsOneWidget);

      await sl<SessionCubit>().close();
    });

    testWidgets('volver a la pestaña Menú recarga el catálogo', (tester) async {
      final ctx = await startSession(
        tester,
        branches: FakeBranchesRepository(),
      );

      await tester.tap(find.text('Menú'));
      await tester.pumpAndSettle();
      verify(() => ctx.getMenu(1)).called(1);

      await tester.tap(find.text('Carrito'));
      await tester.pumpAndSettle();

      when(() => ctx.getMenu(1)).thenAnswer(
        (_) async => Success(
          Menu(
            categories: const [almuerzos],
            products: [product(id: 7, nombre: 'Encebollado')],
          ),
        ),
      );

      await tester.tap(find.text('Menú'));
      await tester.pumpAndSettle();

      verify(() => ctx.getMenu(1)).called(1);
      expect(find.text('Encebollado'), findsOneWidget);

      await sl<SessionCubit>().close();
    });
  });
}
