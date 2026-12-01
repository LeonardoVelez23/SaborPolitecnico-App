import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/domain/repositories/profile_repository.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/change_password_usecases.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/profile_photo_usecases.dart';
import 'package:sabor_politecnico/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/change_password_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/edit_profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/photo_picker.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/fake_token_storage.dart';
import '../../helpers/stub_adapter.dart';

final fotoFecha = DateTime.utc(2026, 11, 14, 10);

final ana = UserProfile(
  identificacion: '1300000001',
  nombres: 'Ana María',
  apellidos: 'López',
  correo: 'ana@espam.edu.ec',
  telefono: '0987654321',
  fotoActualizadaEn: fotoFecha,
);

final anaSinFoto = ana.withPhotoDate(null);

/// Bytes de una "imagen" (el contenido no importa en las pruebas).
final fotoBytes = Uint8List.fromList([0xff, 0xd8, 0xff, 1, 2, 3]);

const cambios = ProfileChanges(
  nombres: 'Ana',
  apellidos: 'López',
  telefono: '',
);

class _MockRepository extends Mock implements ProfileRepository {}

class _MockGetProfile extends Mock implements GetProfileUseCase {}

class _MockGetPhoto extends Mock implements GetProfilePhotoUseCase {}

class _MockUpdate extends Mock implements UpdateProfileUseCase {}

class _MockUpload extends Mock implements UploadProfilePhotoUseCase {}

class _MockDeletePhoto extends Mock implements DeleteProfilePhotoUseCase {}

class _MockRequestCode extends Mock implements RequestPasswordCodeUseCase {}

class _MockChangePassword extends Mock implements ChangePasswordUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(cambios);
    registerFallbackValue(Uint8List(0));
  });

  group('datos', () {
    test('GET perfil lee los datos y la fecha de la foto', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'id': 3,
            'identificacion': '1300000001',
            'nombres': 'Ana María',
            'apellidos': 'López',
            'correo_electronico': 'ana@espam.edu.ec',
            'telefono': '0987654321',
            'tipo_cliente': 'Estudiante',
            'foto_actualizada_en': '2026-11-14T10:00:00.000Z',
          },
        },
      );

      final profile = await ProfileRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).getProfile();

      expect(adapter.lastRequest!.path, 'perfil');
      expect(profile, ana);
      expect(profile.iniciales, 'AL');
    });

    test('sin foto (404) devuelve null', () async {
      final adapter = StubAdapter(
        statusCode: 404,
        body: {'success': false, 'message': 'No tienes foto de perfil'},
      );

      final photo = await ProfileRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).getPhoto();

      expect(photo, isNull);
    });

    test('la foto se descarga y se sube en base64', () async {
      final get = StubAdapter(
        body: {
          'success': true,
          'data': {'tipo': 'image/jpeg', 'imagen': base64Encode(fotoBytes)},
        },
      );
      expect(
        await ProfileRemoteDataSourceImpl(apiClientWith(get)).getPhoto(),
        fotoBytes,
      );

      final put = StubAdapter(
        body: {
          'success': true,
          'data': {'foto_actualizada_en': '2026-11-14T10:00:00.000Z'},
        },
      );
      final fecha = await ProfileRemoteDataSourceImpl(
        apiClientWith(put),
      ).uploadPhoto(fotoBytes);

      expect(put.lastRequest!.method, 'PUT');
      expect(put.lastRequest!.path, 'perfil/foto');
      expect(put.lastRequest!.data, {'imagen': base64Encode(fotoBytes)});
      expect(fecha, fotoFecha);
    });

    test('editar envía solo nombres, apellidos, teléfono y tipo', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {
            'identificacion': '1300000001',
            'nombres': 'Ana',
            'apellidos': 'López',
            'correo_electronico': 'ana@espam.edu.ec',
            'telefono': null,
            'tipo_cliente': 'Docente',
          },
        },
      );

      await ProfileRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).updateProfile(cambios);

      expect(adapter.lastRequest!.data, {
        'nombres': 'Ana',
        'apellidos': 'López',
        'telefono': '',
      });
    });

    test('cambiar la contraseña envía el OTP a PUT perfil', () async {
      final adapter = StubAdapter(body: {'success': true});

      await ProfileRemoteDataSourceImpl(
        apiClientWith(adapter),
      ).changePassword(otp: '123456', newPassword: 'Nueva#2026');

      expect(adapter.lastRequest!.path, 'perfil');
      expect(adapter.lastRequest!.data, {
        'contrasenia': 'Nueva#2026',
        'otp': '123456',
      });
    });
  });

  group('casos de uso', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('no guarda sin nombres', () async {
      final result = await UpdateProfileUseCase(repository)(
        const ProfileChanges(nombres: '  ', apellidos: 'López', telefono: ''),
      );

      expect((result as Failed).failure.code, MessageCode.enterNames);
      verifyNever(() => repository.updateProfile(any()));
    });

    test('la contraseña nueva cumple la política', () async {
      final result = await ChangePasswordUseCase(repository)(
        otp: '123456',
        newPassword: 'corta',
        confirmPassword: 'corta',
      );

      expect(result, isA<Failed<void>>());
      verifyNever(
        () => repository.changePassword(
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });
  });

  group('ProfileViewModel', () {
    late _MockGetProfile getProfile;
    late _MockGetPhoto getPhoto;
    late _MockUpdate update;
    late _MockUpload upload;
    late _MockDeletePhoto deletePhoto;

    setUp(() {
      getProfile = _MockGetProfile();
      getPhoto = _MockGetPhoto();
      update = _MockUpdate();
      upload = _MockUpload();
      deletePhoto = _MockDeletePhoto();
    });

    ProfileViewModel build() =>
        ProfileViewModel(getProfile, getPhoto, update, upload, deletePhoto);

    blocTest<ProfileViewModel, ProfileState>(
      'carga el perfil y luego la foto',
      setUp: () {
        when(getProfile.call).thenAnswer((_) async => Success(ana));
        when(getPhoto.call).thenAnswer((_) async => Success(fotoBytes));
      },
      build: build,
      act: (vm) => vm.load(),
      expect: () => [
        ProfileState(status: ProfileStatus.ready, profile: ana),
        ProfileState(
          status: ProfileStatus.ready,
          profile: ana,
          photo: fotoBytes,
        ),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'sin foto no la pide',
      setUp: () =>
          when(getProfile.call).thenAnswer((_) async => Success(anaSinFoto)),
      build: build,
      act: (vm) => vm.load(),
      verify: (_) => verifyNever(getPhoto.call),
    );

    blocTest<ProfileViewModel, ProfileState>(
      'guardar conserva la foto',
      setUp: () => when(
        () => update(any()),
      ).thenAnswer((_) async => Success(anaSinFoto)),
      build: build,
      seed: () => ProfileState(
        status: ProfileStatus.ready,
        profile: ana,
        photo: fotoBytes,
      ),
      act: (vm) => vm.save(cambios),
      skip: 1,
      expect: () => [
        ProfileState(
          status: ProfileStatus.ready,
          profile: ana,
          photo: fotoBytes,
          action: ProfileAction.saved,
        ),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'subir y quitar la foto',
      setUp: () {
        when(() => upload(any())).thenAnswer((_) async => Success(fotoFecha));
        when(deletePhoto.call).thenAnswer((_) async => const Success(null));
      },
      build: build,
      seed: () =>
          ProfileState(status: ProfileStatus.ready, profile: anaSinFoto),
      act: (vm) async {
        await vm.setPhoto(fotoBytes);
        await vm.removePhoto();
      },
      expect: () => [
        ProfileState(
          status: ProfileStatus.ready,
          profile: anaSinFoto,
          action: ProfileAction.uploadingPhoto,
        ),
        ProfileState(
          status: ProfileStatus.ready,
          profile: ana,
          photo: fotoBytes,
          action: ProfileAction.photoUpdated,
        ),
        ProfileState(
          status: ProfileStatus.ready,
          profile: ana,
          photo: fotoBytes,
          action: ProfileAction.uploadingPhoto,
        ),
        ProfileState(
          status: ProfileStatus.ready,
          profile: anaSinFoto,
          action: ProfileAction.photoRemoved,
        ),
      ],
    );

    blocTest<ProfileViewModel, ProfileState>(
      'si falla la subida conserva la foto anterior',
      setUp: () => when(() => upload(any())).thenAnswer(
        (_) async =>
            const Failed(ServerFailure('La imagen es demasiado grande')),
      ),
      build: build,
      seed: () =>
          ProfileState(status: ProfileStatus.ready, profile: anaSinFoto),
      act: (vm) => vm.setPhoto(fotoBytes),
      skip: 1,
      expect: () => [
        ProfileState(
          status: ProfileStatus.ready,
          profile: anaSinFoto,
          actionError: const ServerFailure('La imagen es demasiado grande'),
        ),
      ],
    );
  });

  group('vistas', () {
    late _MockGetProfile getProfile;
    late _MockGetPhoto getPhoto;
    late _MockUpdate update;
    late _MockUpload upload;
    late ProfileViewModel viewModel;

    setUp(() {
      getProfile = _MockGetProfile();
      getPhoto = _MockGetPhoto();
      update = _MockUpdate();
      upload = _MockUpload();
      viewModel = ProfileViewModel(
        getProfile,
        getPhoto,
        update,
        upload,
        _MockDeletePhoto(),
      );
      when(getProfile.call).thenAnswer((_) async => Success(anaSinFoto));
    });

    tearDown(() => viewModel.close());

    Future<void> pump(WidgetTester tester, Widget child) async {
      await viewModel.load();
      await tester.pumpWidget(
        BlocProvider.value(
          value: viewModel,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: child,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra iniciales, nombre y correo', (tester) async {
      await pump(tester, const ProfileView());

      expect(find.text('AL'), findsOneWidget);
      expect(find.text('Ana María López'), findsOneWidget);
      expect(find.text('ana@espam.edu.ec'), findsOneWidget);
      expect(
        find.text('Estudiante'),
        findsNothing,
      ); // tipo de cliente eliminado
    });

    testWidgets('elegir una foto de la galería la sube y la muestra', (
      tester,
    ) async {
      PhotoSource? pedida;
      when(() => upload(any())).thenAnswer((_) async => Success(fotoFecha));
      await pump(
        tester,
        ProfileView(
          pickPhoto: (source) async {
            pedida = source;
            return fotoBytes;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('profile_avatar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('photo_remove')), findsNothing);
      await tester.tap(find.byKey(const Key('photo_gallery')));
      await tester.pumpAndSettle();

      expect(pedida, PhotoSource.gallery);
      verify(() => upload(fotoBytes)).called(1);
      expect(find.byKey(const Key('profile_photo')), findsOneWidget);
      expect(find.text('Foto de perfil actualizada'), findsOneWidget);
    });

    testWidgets('editar datos guarda los cambios', (tester) async {
      when(() => update(any())).thenAnswer((_) async => Success(anaSinFoto));
      await pump(tester, const EditProfileView());

      expect(find.text('1300000001'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('edit_nombres')), 'Ana');
      await tester.enterText(find.byKey(const Key('edit_telefono')), '');
      await tester.tap(find.byKey(const Key('edit_save')));
      await tester.pumpAndSettle();

      final enviado =
          verify(() => update(captureAny())).captured.single as ProfileChanges;
      expect(enviado.nombres, 'Ana');
      expect(enviado.telefono, '');
      // El tipo de cliente ya no existe en el formulario (18-11-2026).
      expect(find.byKey(const Key('edit_tipo')), findsNothing);
    });

    testWidgets('cambiar la contraseña: envía el código y luego cambia', (
      tester,
    ) async {
      final requestCode = _MockRequestCode();
      final changePassword = _MockChangePassword();
      when(
        () => requestCode(any()),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => changePassword(
          otp: any(named: 'otp'),
          newPassword: any(named: 'newPassword'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      ).thenAnswer((_) async => const Success(null));
      final vm = ChangePasswordViewModel(requestCode, changePassword);
      addTearDown(vm.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: vm,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: Navigator(
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => const Scaffold()),
              initialRoute: '/',
            ),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).last,
      );
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const ChangePasswordView(correo: 'ana@espam.edu.ec'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('ana@espam.edu.ec'), findsOneWidget);
      await tester.tap(find.byKey(const Key('password_send_code')));
      await tester.pumpAndSettle();
      verify(() => requestCode('ana@espam.edu.ec')).called(1);

      await tester.enterText(find.byKey(const Key('password_otp')), '123456');
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('password_new')),
          matching: find.byType(TextFormField),
        ),
        'Nueva#2026',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('password_confirm')),
          matching: find.byType(TextFormField),
        ),
        'Nueva#2026',
      );
      await tester.tap(find.byKey(const Key('password_change')));
      await tester.pump();

      verify(
        () => changePassword(
          otp: '123456',
          newPassword: 'Nueva#2026',
          confirmPassword: 'Nueva#2026',
        ),
      ).called(1);
      expect(vm.state.status, ChangePasswordStatus.done);
    });

    Future<ChangePasswordViewModel> pumpPassword(
      WidgetTester tester, {
      required String correo,
      required _MockRequestCode requestCode,
      VoidCallback? onReloadEmail,
    }) async {
      final vm = ChangePasswordViewModel(requestCode, _MockChangePassword());
      addTearDown(vm.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: vm,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: ChangePasswordView(
              correo: correo,
              onReloadEmail: onReloadEmail,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return vm;
    }

    testWidgets('cuenta de Google sin contraseña: "Crear contraseña"', (
      tester,
    ) async {
      final vm = ChangePasswordViewModel(
        _MockRequestCode(),
        _MockChangePassword(),
      );
      addTearDown(vm.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: vm,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: const ChangePasswordView(
              correo: 'ana@gmail.com',
              hasPassword: false,
            ),
          ),
        ),
      );

      expect(find.text('Crear contraseña'), findsOneWidget);
      expect(find.text('Cambiar contraseña'), findsNothing);
    });

    testWidgets('reenviar el código no oculta el formulario (UX-02)', (
      tester,
    ) async {
      final requestCode = _MockRequestCode();
      when(
        () => requestCode(any()),
      ).thenAnswer((_) async => const Success(null));
      await pumpPassword(
        tester,
        correo: 'ana@espam.edu.ec',
        requestCode: requestCode,
      );
      await tester.tap(find.byKey(const Key('password_send_code')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('password_otp')), '123');

      final pending = Completer<Result<void>>();
      when(() => requestCode(any())).thenAnswer((_) => pending.future);
      await tester.tap(find.byKey(const Key('password_resend')));
      await tester.pump();

      // Mientras se reenvía, el formulario y lo escrito siguen ahí.
      expect(find.byKey(const Key('password_otp')), findsOneWidget);
      expect(find.text('123'), findsOneWidget);
      pending.complete(const Success(null));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('password_otp')), findsOneWidget);
    });

    testWidgets('sin correo no pide el código y ofrece reintentar (UX-02)', (
      tester,
    ) async {
      final requestCode = _MockRequestCode();
      var reloads = 0;
      final vm = await pumpPassword(
        tester,
        correo: '',
        requestCode: requestCode,
        onReloadEmail: () => reloads++,
      );

      expect(find.byKey(const Key('password_no_email')), findsOneWidget);
      expect(find.byKey(const Key('password_send_code')), findsNothing);
      await tester.tap(find.text('Reintentar'));
      expect(reloads, 1);
      await vm.sendCode('');
      verifyNever(() => requestCode(any()));
    });

    testWidgets('editar datos: si el perfil no carga, muestra Reintentar '
        '(UX-03)', (tester) async {
      when(
        getProfile.call,
      ).thenAnswer((_) async => const Failed(NetworkFailure('sin red')));
      await pump(tester, const EditProfileView());

      expect(find.byKey(const Key('edit_profile_error')), findsOneWidget);
      when(getProfile.call).thenAnswer((_) async => Success(anaSinFoto));
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit_nombres')), findsOneWidget);
    });

    testWidgets('cerrar sesión borra antes el token de avisos (RF-47)', (
      tester,
    ) async {
      final session = SessionCubit(FakeTokenStorage());
      await session.start('jwt');
      final calls = <String>[];
      session.stream.listen((status) => calls.add('session:${status.name}'));
      await viewModel.load();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: viewModel),
            BlocProvider.value(value: session),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: appLocales,
            home: ProfileView(
              beforeLogout: () async => calls.add('push:signOut'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('profile_logout')),
        200,
      );
      await tester.tap(find.byKey(const Key('profile_logout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile_logout_confirm')));
      await tester.pumpAndSettle();

      expect(calls, ['push:signOut', 'session:unauthenticated']);
      await session.close();
    });

    testWidgets('Perfil muestra Licencias y créditos (UX-09)', (tester) async {
      await pump(tester, const ProfileView());
      await tester.scrollUntilVisible(
        find.byKey(const Key('profile_licenses')),
        200,
      );
      expect(find.text('Licencias y créditos'), findsOneWidget);
    });
  });
}
