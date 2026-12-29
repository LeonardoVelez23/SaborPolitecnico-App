import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:sabor_politecnico/features/addresses/data/models/delivery_address_model.dart';
import 'package:sabor_politecnico/features/addresses/domain/address_rules.dart';
import 'package:sabor_politecnico/features/addresses/domain/entities/address_input.dart';
import 'package:sabor_politecnico/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/create_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/delete_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:sabor_politecnico/features/addresses/domain/usecases/update_address_usecase.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/address_form_view.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/addresses_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/fake_tile_provider.dart';
import '../../helpers/location_fakes.dart';
import '../../helpers/stub_adapter.dart';

const _casa = DeliveryAddress(
  id: 1,
  alias: 'Casa',
  calle: 'Av. 10 de Agosto 123',
  referencia: 'Portón azul',
  latitud: -0.8462,
  longitud: -80.1652,
);

const _trabajo = DeliveryAddress(
  id: 2,
  alias: 'Trabajo',
  calle: 'Calle Bolívar 456',
  latitud: -0.8501,
  longitud: -80.1702,
);

class _MockAddressesRepo extends Mock implements AddressesRepository {}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: home,
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const AddressInput(
        alias: 'Casa',
        calle: 'Calle 1',
        latitud: -0.84,
        longitud: -80.16,
      ),
    );
  });

  group('DeliveryAddressModel y DataSource', () {
    test('lee dirección con coordenadas numéricas o texto de Postgres', () {
      final list = DeliveryAddressModel.listFromJson([
        {
          'id': 1,
          'alias': 'Casa',
          'calle': 'Av. 10 de Agosto 123',
          'referencia': '  Portón azul ',
          'latitud': '-0.846200',
          'longitud': '-80.165200',
        },
        {
          'id': 2,
          'alias': 'Trabajo',
          'calle': 'Calle Bolívar 456',
          'referencia': '   ',
          'latitud': -0.8501,
          'longitud': -80.1702,
        },
      ]);

      expect(list, [_casa, _trabajo]);
    });

    test(
      'coordenadas fuera de rango o cuerpo inválido lanzan ServerException',
      () {
        expect(
          () => DeliveryAddressModel.fromJson({
            'id': 1,
            'alias': 'Casa',
            'calle': 'X',
            'latitud': 95,
            'longitud': -80,
          }),
          throwsA(isA<ServerException>()),
        );
        expect(
          () => DeliveryAddressModel.listFromJson({'items': []}),
          throwsA(isA<ServerException>()),
        );
      },
    );

    test('CRUD contra direcciones envía rutas y cuerpos esperados', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': [
            {
              'id': 1,
              'alias': 'Casa',
              'calle': 'Av. 10 de Agosto 123',
              'referencia': 'Portón azul',
              'latitud': -0.8462,
              'longitud': -80.1652,
            },
          ],
        },
      );
      final ds = AddressesRemoteDataSourceImpl(apiClientWith(adapter));

      expect(await ds.getAddresses(), [_casa]);
      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, 'direcciones');

      final createAdapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {
            'id': 1,
            'alias': 'Casa',
            'calle': 'Av. 10 de Agosto 123',
            'referencia': 'Portón azul',
            'latitud': -0.8462,
            'longitud': -80.1652,
          },
        },
      );
      final created =
          await AddressesRemoteDataSourceImpl(
            apiClientWith(createAdapter),
          ).createAddress(
            const AddressInput(
              alias: 'Casa',
              calle: 'Av. 10 de Agosto 123',
              referencia: 'Portón azul',
              latitud: -0.8462,
              longitud: -80.1652,
            ),
          );
      expect(created, _casa);
      expect(createAdapter.lastRequest!.method, 'POST');
      expect(createAdapter.lastRequest!.path, 'direcciones');
      expect(createAdapter.lastRequest!.data, {
        'alias': 'Casa',
        'calle': 'Av. 10 de Agosto 123',
        'referencia': 'Portón azul',
        'latitud': -0.8462,
        'longitud': -80.1652,
      });

      final putAdapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'id': 1,
            'alias': 'Casa nueva',
            'calle': 'Calle 2',
            'referencia': null,
            'latitud': -0.85,
            'longitud': -80.16,
          },
        },
      );
      final updated =
          await AddressesRemoteDataSourceImpl(
            apiClientWith(putAdapter),
          ).updateAddress(
            1,
            const AddressInput(
              alias: 'Casa nueva',
              calle: 'Calle 2',
              latitud: -0.85,
              longitud: -80.16,
            ),
          );
      expect(updated.alias, 'Casa nueva');
      expect(putAdapter.lastRequest!.method, 'PUT');
      expect(putAdapter.lastRequest!.path, 'direcciones/1');

      final delAdapter = StubAdapter(body: {'success': true});
      await AddressesRemoteDataSourceImpl(
        apiClientWith(delAdapter),
      ).deleteAddress(1);
      expect(delAdapter.lastRequest!.method, 'DELETE');
      expect(delAdapter.lastRequest!.path, 'direcciones/1');
    });

    test(
      '409 limite_direcciones conserva el mensaje y código del servidor',
      () async {
        final adapter = StubAdapter(
          statusCode: 409,
          body: {
            'success': false,
            'codigo': 'limite_direcciones',
            'message': 'Solo puedes guardar hasta 5 direcciones',
          },
        );
        final ds = AddressesRemoteDataSourceImpl(apiClientWith(adapter));

        await expectLater(
          () => ds.createAddress(
            const AddressInput(
              alias: 'Sexta',
              calle: 'Calle 6',
              latitud: -0.84,
              longitud: -80.16,
            ),
          ),
          throwsA(
            isA<ServerException>()
                .having((e) => e.statusCode, 'statusCode', 409)
                .having((e) => e.apiCode, 'apiCode', 'limite_direcciones')
                .having(
                  (e) => e.message,
                  'message',
                  'Solo puedes guardar hasta 5 direcciones',
                ),
          ),
        );
      },
    );
  });

  group('AddressRules y UseCases', () {
    test('valida obligatorios, largos máximos y coordenadas', () {
      expect(AddressRules.validateAlias('  '), MessageCode.enterAddressAlias);
      expect(
        AddressRules.validateAlias('a' * 41),
        MessageCode.addressAliasTooLong,
      );
      expect(AddressRules.validateStreet(''), MessageCode.enterAddressStreet);
      expect(
        AddressRules.validateStreet('a' * 201),
        MessageCode.addressStreetTooLong,
      );
      expect(AddressRules.validateReference(''), isNull);
      expect(
        AddressRules.validateReference('a' * 201),
        MessageCode.addressReferenceTooLong,
      );
      expect(
        AddressRules.validatePoint(null),
        MessageCode.addressLocationRequired,
      );
      expect(
        AddressRules.validatePoint(const GeoPoint(91, 0)),
        MessageCode.invalidLatitude,
      );
      expect(
        AddressRules.validatePoint(const GeoPoint(0, 181)),
        MessageCode.invalidLongitude,
      );
    });

    test(
      'CreateAddressUseCase valida antes de llamar al repositorio',
      () async {
        final repo = _MockAddressesRepo();
        final result = await CreateAddressUseCase(repo)(
          const AddressInput(
            alias: '',
            calle: 'Av. 1',
            latitud: -0.84,
            longitud: -80.16,
          ),
        );

        expect((result as Failed).failure.code, MessageCode.enterAddressAlias);
        verifyNever(() => repo.createAddress(any()));
      },
    );

    test(
      'CreateAddressUseCase limpia espacios y envía al repositorio',
      () async {
        final repo = _MockAddressesRepo();
        when(
          () => repo.createAddress(any()),
        ).thenAnswer((_) async => const Success(_casa));

        final result = await CreateAddressUseCase(repo)(
          const AddressInput(
            alias: '  Casa  ',
            calle: ' Av. 10 de Agosto 123 ',
            referencia: '   ',
            latitud: -0.8462,
            longitud: -80.1652,
          ),
        );

        expect(result, const Success(_casa));
        verify(
          () => repo.createAddress(
            const AddressInput(
              alias: 'Casa',
              calle: 'Av. 10 de Agosto 123',
              latitud: -0.8462,
              longitud: -80.1652,
            ),
          ),
        ).called(1);
      },
    );
  });

  group('ViewModels', () {
    late _MockAddressesRepo repo;

    setUp(() => repo = _MockAddressesRepo());

    blocTest<AddressesViewModel, AddressesState>(
      'carga direcciones y elimina una de la lista',
      setUp: () {
        when(
          repo.getAddresses,
        ).thenAnswer((_) async => const Success([_casa, _trabajo]));
        when(
          () => repo.deleteAddress(1),
        ).thenAnswer((_) async => const Success(null));
      },
      build: () => AddressesViewModel(
        GetAddressesUseCase(repo),
        DeleteAddressUseCase(repo),
      ),
      act: (vm) async {
        await vm.load();
        await vm.delete(1);
      },
      expect: () => [
        const AddressesState(),
        const AddressesState(
          status: AddressesStatus.ready,
          addresses: [_casa, _trabajo],
        ),
        const AddressesState(
          status: AddressesStatus.ready,
          addresses: [_casa, _trabajo],
          deletingId: 1,
        ),
        const AddressesState(
          status: AddressesStatus.ready,
          addresses: [_trabajo],
        ),
      ],
    );

    blocTest<AddressFormViewModel, AddressFormState>(
      '409 limite_direcciones deja el error del servidor en el formulario',
      setUp: () {
        when(() => repo.createAddress(any())).thenAnswer(
          (_) async => const Failed(
            ServerFailure(
              'Solo puedes guardar hasta 5 direcciones',
              statusCode: 409,
              apiCode: 'limite_direcciones',
            ),
          ),
        );
      },
      build: () => AddressFormViewModel(
        CreateAddressUseCase(repo),
        UpdateAddressUseCase(repo),
      ),
      act: (vm) => vm.submit(
        alias: 'Sexta',
        street: 'Calle 6',
        point: const GeoPoint(-0.84, -80.16),
      ),
      expect: () => [
        const AddressFormState(busy: true),
        const AddressFormState(
          failure: ServerFailure(
            'Solo puedes guardar hasta 5 direcciones',
            statusCode: 409,
            apiCode: 'limite_direcciones',
          ),
        ),
      ],
    );
  });

  group('Vistas', () {
    late _MockAddressesRepo repo;

    setUp(() => repo = _MockAddressesRepo());

    testWidgets(
      'AddressesView con 5 direcciones deshabilita agregar y lo explica',
      (tester) async {
        final five = [
          for (var i = 1; i <= 5; i++)
            DeliveryAddress(
              id: i,
              alias: 'Dirección $i',
              calle: 'Calle $i',
              latitud: -0.84,
              longitud: -80.16,
            ),
        ];
        when(repo.getAddresses).thenAnswer((_) async => Success(five));
        final vm = AddressesViewModel(
          GetAddressesUseCase(repo),
          DeleteAddressUseCase(repo),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: vm,
              child: AddressesView(onAdd: () {}, onEdit: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('addresses_limit_banner')), findsOneWidget);
        expect(find.textContaining('máximo de 5 direcciones'), findsOneWidget);
        final addBtn = tester.widget<ButtonStyleButton>(
          find.byKey(const Key('addresses_add')),
        );
        expect(addBtn.onPressed, isNull);
      },
    );

    testWidgets(
      'borrar dirección pide confirmación antes de llamar al servidor',
      (tester) async {
        when(repo.getAddresses).thenAnswer((_) async => const Success([_casa]));
        when(
          () => repo.deleteAddress(1),
        ).thenAnswer((_) async => const Success(null));
        final vm = AddressesViewModel(
          GetAddressesUseCase(repo),
          DeleteAddressUseCase(repo),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: vm,
              child: AddressesView(onAdd: () {}, onEdit: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('address_delete_1')));
        await tester.pumpAndSettle();
        expect(find.text('¿Eliminar esta dirección?'), findsOneWidget);

        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        verifyNever(() => repo.deleteAddress(any()));

        await tester.tap(find.byKey(const Key('address_delete_1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('address_delete_confirm')));
        await tester.pumpAndSettle();

        verify(() => repo.deleteAddress(1)).called(1);
        expect(find.text('Dirección eliminada'), findsOneWidget);
        expect(find.text('Aún no tienes direcciones'), findsOneWidget);
      },
    );

    testWidgets(
      'AddressFormView muestra aviso de privacidad, pin fijo, Usar mi ubicación y guarda',
      (tester) async {
        tester.view
          ..physicalSize = const Size(900, 2400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final location = FakeLocationProvider(
          const GeoPoint(-0.8123, -80.2345),
        );
        final mapController = MapController();
        addTearDown(mapController.dispose);
        DeliveryAddress? saved;
        when(() => repo.createAddress(any())).thenAnswer((invocation) async {
          final input = invocation.positionalArguments.first as AddressInput;
          return Success(
            DeliveryAddress(
              id: 9,
              alias: input.alias,
              calle: input.calle,
              referencia: input.referencia,
              latitud: input.latitud,
              longitud: input.longitud,
            ),
          );
        });
        final vm = AddressFormViewModel(
          CreateAddressUseCase(repo),
          UpdateAddressUseCase(repo),
        );
        addTearDown(vm.close);

        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: vm,
              child: AddressFormView(
                locationProvider: location,
                tileProvider: FakeTileProvider(),
                mapController: mapController,
                openUrl: (_) async => true,
                onSaved: (address) => saved = address,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byKey(const Key('picker_center_pin')), findsOneWidget);
        expect(
          find.text('Tu ubicación solo se envía si guardas esta dirección.'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('address_use_my_location')));
        await tester.pumpAndSettle();
        expect(location.calls, 1);
        expect(mapController.camera.center, const LatLng(-0.8123, -80.2345));

        await tester.enterText(
          find.byKey(const Key('address_field_alias')),
          'Casa',
        );
        await tester.enterText(
          find.byKey(const Key('address_field_street')),
          'Av. 10 de Agosto',
        );
        await tester.enterText(
          find.byKey(const Key('address_field_reference')),
          'Frente al parque',
        );
        await tester.ensureVisible(
          find.byKey(const Key('address_form_submit')),
        );
        await tester.tap(find.byKey(const Key('address_form_submit')));
        await tester.pumpAndSettle();

        expect(saved?.id, 9);
        expect(saved?.latitud, closeTo(-0.8123, 0.0001));
        expect(saved?.longitud, closeTo(-80.2345, 0.0001));
      },
    );
  });
}
