import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/privacy_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/data/models/my_data_model.dart';
import 'package:sabor_politecnico/features/profile/data/models/user_profile_model.dart';
import 'package:sabor_politecnico/features/profile/data/repositories/privacy_repository_impl.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_my_data_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/fake_session_controller.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/social_fakes.dart';
import '../../helpers/stub_adapter.dart';
import 'privacy_test.dart' show misDatosJson;

class _MockGetMyData extends Mock implements GetMyDataUseCase {}

void main() {
  late FakeSocialSignIn google;
  late StubAdapter adapter;

  PrivacyRepositoryImpl repo({int status = 200}) {
    adapter = StubAdapter(statusCode: status, body: {'success': true});
    return PrivacyRepositoryImpl(
      PrivacyRemoteDataSourceImpl(apiClientWith(adapter)),
      google,
    );
  }

  setUp(() => google = FakeSocialSignIn());

  test('el perfil lee clave_propia (sin el dato, tiene contraseña)', () {
    final base = {
      'identificacion': '1312345678',
      'correo_electronico': 'ana@gmail.com',
    };
    expect(UserProfileModel.fromJson(base).hasPassword, isTrue);
    expect(
      UserProfileModel.fromJson({...base, 'clave_propia': false}).hasPassword,
      isFalse,
    );
  });

  test('sin contraseña: confirma con Google y envía el id_token', () async {
    final result = await repo().deleteAccountReauthenticated();

    expect((result as Success).value, isTrue);
    expect(adapter.lastRequest!.method, 'DELETE');
    expect(adapter.lastRequest!.path, 'privacidad/mi-cuenta');
    expect(adapter.lastRequest!.data, {'id_token': 'firebase-id-token'});
    expect(google.current, isNull);
  });

  test('cerrar la ventana de Google no elimina nada', () async {
    google.token = null;
    final result = await repo().deleteAccountReauthenticated();

    expect((result as Success).value, isFalse);
    expect(adapter.lastRequest, isNull);
  });

  group('PrivacyViewModel', () {
    late SessionCubit session;
    late _MockGetMyData getMyData;

    setUp(() {
      session = createTestSessionCubit(FakeTokenStorage('jwt'));
      getMyData = _MockGetMyData();
      when(
        () => getMyData(),
      ).thenAnswer((_) async => Success(MyDataModel.fromJson(misDatosJson())));
    });

    tearDown(() => session.close());

    test('con Google elimina y cierra la sesión', () async {
      await session.start('jwt');
      final vm = PrivacyViewModel(
        getMyData,
        DeleteAccountUseCase(repo()),
        session,
      );

      await vm.deleteAccountWithProvider();

      expect(vm.state.deleteStatus, DeleteStatus.deleted);
      expect(session.state, SessionStatus.unauthenticated);
      await vm.close();
    });

    test('si cierra la ventana vuelve al diálogo sin error', () async {
      google.token = null;
      await session.start('jwt');
      final vm = PrivacyViewModel(
        getMyData,
        DeleteAccountUseCase(repo()),
        session,
      );

      await vm.deleteAccountWithProvider();

      expect(vm.state.deleteStatus, DeleteStatus.idle);
      expect(vm.state.deleteError, isNull);
      expect(session.state, SessionStatus.authenticated);
      await vm.close();
    });

    testWidgets('el diálogo no pide contraseña y ofrece confirmar con Google', (
      tester,
    ) async {
      final vm = PrivacyViewModel(
        getMyData,
        DeleteAccountUseCase(repo()),
        session,
      );
      await vm.load();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider.value(
            value: vm,
            child: const PrivacyView(hasPassword: false),
          ),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('privacy_delete')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('privacy_delete')));
      await tester.pumpAndSettle();

      expect(find.textContaining('vuelve a entrar con Google'), findsOneWidget);

      expect(find.byKey(const Key('privacy_delete_password')), findsNothing);
      expect(find.text('Confirmar con Google'), findsOneWidget);
      await vm.close();
    });
  });
}
