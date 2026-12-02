import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/privacy_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/data/models/my_data_model.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/privacy_repository.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_my_data_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/fake_session_controller.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/stub_adapter.dart';

/// Respuesta real de `GET /privacidad/mis-datos`.
Map<String, dynamic> misDatosJson() => {
  'generado_en': '2026-11-13T15:00:00.000Z',
  'cliente': {
    'identificacion': '1312345678',
    'nombres': 'Ana',
    'apellidos': 'Mera',
    'correo_electronico': 'ana@espam.edu.ec',
    'telefono': null,
    'tipo_cliente': 'Estudiante',
    'registrado_en': '2026-11-13T14:00:00.000Z',
    'actualizado_en': '2026-11-13T14:00:00.000Z',
  },
  'aceptacion_legal': {
    'version': '2026-11-13',
    'aceptado_en': '2026-11-13T14:00:00.000Z',
  },
  'pedidos': [
    {'id': 1, 'estado': 'entregado', 'valor_total': 5, 'productos': []},
  ],
};

class _MockRepository extends Mock implements PrivacyRepository {}

class _MockGetMyData extends Mock implements GetMyDataUseCase {}

class _MockDelete extends Mock implements DeleteAccountUseCase {}

void main() {
  final datos = MyDataModel.fromJson(misDatosJson());

  group('datos', () {
    test('MyDataModel lee la respuesta y guarda el JSON para exportar', () {
      expect(datos.nombreCompleto, 'Ana Mera');
      expect(datos.telefono, isNull);
      expect(datos.legalVersion, '2026-11-13');
      expect(datos.pedidos, 1);
      expect(jsonDecode(datos.exportJson), misDatosJson());
    });

    test('eliminar envía la contraseña en el cuerpo del DELETE', () async {
      final adapter = StubAdapter(body: {'success': true, 'message': 'ok'});

      await PrivacyRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).deleteAccount('Segura#2026');

      expect(adapter.lastRequest!.method, 'DELETE');
      expect(adapter.lastRequest!.path, 'privacidad/mi-cuenta');
      expect(adapter.lastRequest!.data, {'contrasenia': 'Segura#2026'});
    });

    test('DeleteAccountUseCase exige la contraseña', () async {
      final repository = _MockRepository();

      final result = await DeleteAccountUseCase(repository)('');

      expect((result as Failed).failure, isA<ValidationFailure>());
      verifyNever(() => repository.deleteAccount(any()));
    });
  });

  group('PrivacyViewModel', () {
    late _MockGetMyData getMyData;
    late _MockDelete delete;
    late SessionCubit session;

    setUp(() {
      getMyData = _MockGetMyData();
      delete = _MockDelete();
      session = createTestSessionCubit(FakeTokenStorage('jwt'));
      when(() => getMyData()).thenAnswer((_) async => Success(datos));
    });

    tearDown(() => session.close());

    blocTest<PrivacyViewModel, PrivacyState>(
      'carga los datos',
      build: () => PrivacyViewModel(getMyData, delete, session),
      act: (vm) => vm.load(),
      expect: () => [
        const PrivacyState(),
        PrivacyState(status: PrivacyStatus.ready, data: datos),
      ],
    );

    test('eliminar con éxito cierra la sesión', () async {
      when(() => delete(any())).thenAnswer((_) async => const Success(null));
      await session.start('jwt');
      final vm = PrivacyViewModel(getMyData, delete, session);

      await vm.deleteAccount('Segura#2026');

      expect(vm.state.deleteStatus, DeleteStatus.deleted);
      expect(session.state, SessionStatus.unauthenticated);
      await vm.close();
    });

    test('eliminar con éxito deja de recibir avisos en el teléfono', () async {
      when(() => delete(any())).thenAnswer((_) async => const Success(null));
      await session.start('jwt');
      var cleaned = 0;
      final vm = PrivacyViewModel(
        getMyData,
        delete,
        session,
        onAccountDeleted: () async => cleaned++,
      );

      await vm.deleteAccount('Segura#2026');
      expect(cleaned, 1);

      when(
        () => delete(any()),
      ).thenAnswer((_) async => const Failed(ServerFailure('error')));
      await vm.deleteAccount('Segura#2026');
      expect(cleaned, 1);
      await vm.close();
    });

    test('contraseña incorrecta: muestra el error y sigue la sesión', () async {
      when(() => delete(any())).thenAnswer(
        (_) async =>
            const Failed(ServerFailure('La contraseña no es correcta')),
      );
      await session.start('jwt');
      final vm = PrivacyViewModel(getMyData, delete, session);

      await vm.deleteAccount('Mala#2026');

      expect(vm.state.deleteStatus, DeleteStatus.failure);
      expect(vm.state.deleteError?.message, 'La contraseña no es correcta');
      expect(session.state, SessionStatus.authenticated);
      await vm.close();
    });
  });

  group('PrivacyView', () {
    late _MockGetMyData getMyData;
    late _MockDelete delete;
    late SessionCubit session;

    setUp(() {
      getMyData = _MockGetMyData();
      delete = _MockDelete();
      session = createTestSessionCubit(FakeTokenStorage('jwt'));
      when(() => getMyData()).thenAnswer((_) async => Success(datos));
    });

    tearDown(() => session.close());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider(
            create: (_) => PrivacyViewModel(getMyData, delete, session)..load(),
            child: const PrivacyView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra los datos y los términos aceptados', (tester) async {
      await pump(tester);

      expect(find.text('Ana Mera'), findsOneWidget);
      expect(find.text('ana@espam.edu.ec'), findsOneWidget);
      expect(find.textContaining('Versión 2026-11-13'), findsOneWidget);
    });

    testWidgets('eliminar pide la contraseña y muestra el error', (
      tester,
    ) async {
      when(() => delete(any())).thenAnswer(
        (_) async =>
            const Failed(ServerFailure('La contraseña no es correcta')),
      );
      await pump(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('privacy_delete')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('privacy_delete')));
      await tester.pumpAndSettle();
      expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('privacy_delete_password')),
          matching: find.byType(TextField),
        ),
        'Mala#2026',
      );
      await tester.tap(find.byKey(const Key('privacy_delete_confirm')));
      await tester.pumpAndSettle();

      verify(() => delete('Mala#2026'));
      expect(find.text('La contraseña no es correcta'), findsOneWidget);
    });
  });
}
