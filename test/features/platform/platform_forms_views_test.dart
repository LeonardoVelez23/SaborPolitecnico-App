import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_branch_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_admin_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurants_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/update_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/admin_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/branch_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_detail_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurants_view.dart';

import '../../helpers/fake_tile_provider.dart';
import '../../helpers/location_fakes.dart';
import '../../helpers/platform_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  home: home,
);

void _bigScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(900, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<bool> _noUrl(Uri _) async => true;

void main() {
  late FakePlatformRepository repo;
  setUp(() => repo = FakePlatformRepository());

  group('lista', () {
    testWidgets('«Nuevo restaurante» abre el formulario', (tester) async {
      _bigScreen(tester);
      repo.restaurants = [restaurant(1)];
      final vm = RestaurantsViewModel(GetRestaurantsUseCase(repo))..load();
      var created = 0;
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantsView(onOpen: (_) {}, onCreate: () => created++),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nuevo restaurante'), findsOneWidget);
      await tester.tap(find.byKey(const Key('new_restaurant')));
      expect(created, 1);
      await vm.close();
    });
  });

  group('detalle', () {
    late RestaurantDetailViewModel vm;
    var changes = 0;
    final launched = <String>[];
    var result = true;

    Future<void> pump(WidgetTester tester) async {
      _bigScreen(tester);
      changes = 0;
      launched.clear();
      result = true;
      repo
        ..restaurants = [restaurant(1, nombre: 'Sabor')]
        ..admins = const [
          RestaurantAdmin(
            id: 3,
            restauranteId: 1,
            nombres: 'Ana',
            apellidos: 'Pérez',
            correo: 'ana@sabor.ec',
          ),
        ];
      vm = RestaurantDetailViewModel(
        GetRestaurantUseCase(repo),
        GetRestaurantBranchesUseCase(repo),
        RenewMembershipUseCase(repo),
        SetMembershipExpiryUseCase(repo),
        SuspendRestaurantUseCase(repo),
        ReactivateRestaurantUseCase(repo),
        GetRestaurantAdminsUseCase(repo),
        restaurantId: 1,
        onChanged: () => changes++,
      )..load();
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantDetailView(
              onEdit: (r) async {
                launched.add('edit:${r.nombre}');
                return result;
              },
              onAddBranch: () async {
                launched.add('branch');
                return result;
              },
              onAddAdmin: () async {
                launched.add('admin');
                return result;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('muestra la sección Administradores', (tester) async {
      await pump(tester);
      expect(find.text('Administradores'), findsOneWidget);
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('ana@sabor.ec'), findsOneWidget);
      await vm.close();
    });

    testWidgets('sin administrador lo dice, y si no se leen avisa', (
      tester,
    ) async {
      await pump(tester);
      repo
        ..admins = []
        ..adminsFailure = const ServerFailure('x', statusCode: 403);
      await vm.load();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admins_error')), findsOneWidget);
      repo.adminsFailure = null;
      await vm.load();
      await tester.pumpAndSettle();
      expect(
        find.text('Este restaurante aún no tiene administrador.'),
        findsOneWidget,
      );
      await vm.close();
    });

    for (final (key, launch, message) in [
      ('action_edit', 'edit:Sabor', 'Cambios guardados'),
      ('action_add_branch', 'branch', 'Creado correctamente'),
      ('action_create_admin', 'admin', 'Creado correctamente'),
    ]) {
      testWidgets('$key abre el formulario y al guardar recarga y avisa', (
        tester,
      ) async {
        await pump(tester);
        repo.calls.clear();
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        expect(launched, [launch]);
        expect(find.text(message), findsOneWidget);
        expect(changes, 1);
        expect(repo.calls, contains('get1'));
        await vm.close();
      });
    }

    testWidgets('si se cancela el formulario no recarga ni avisa', (
      tester,
    ) async {
      await pump(tester);
      result = false;
      repo.calls.clear();
      await tester.ensureVisible(find.byKey(const Key('action_add_branch')));
      await tester.tap(find.byKey(const Key('action_add_branch')));
      await tester.pumpAndSettle();
      expect(changes, 0);
      expect(repo.calls, isEmpty);
      expect(find.text('Creado correctamente'), findsNothing);
      await vm.close();
    });
  });

  group('formulario de restaurante', () {
    Restaurant? saved;
    RestaurantFormViewModel build({int? editingId}) => RestaurantFormViewModel(
      CreateRestaurantUseCase(repo),
      UpdateRestaurantUseCase(repo),
      editingId: editingId,
    );

    Future<void> pump(
      WidgetTester tester,
      RestaurantFormViewModel vm, {
      Restaurant? initial,
    }) async {
      _bigScreen(tester);
      saved = null;
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: RestaurantFormView(
              initial: initial,
              onSaved: (r) => saved = r,
            ),
          ),
        ),
      );
    }

    testWidgets('obligatorios marcados, leyenda y errores junto al campo', (
      tester,
    ) async {
      final vm = build();
      await pump(tester, vm);
      expect(find.byKey(const Key('required_fields_legend')), findsOneWidget);
      expect(find.text('Nuevo restaurante'), findsOneWidget);
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.text('Ingresa el nombre del restaurante.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('field_ruc')), '123');
      await tester.enterText(find.byKey(const Key('field_name')), 'Café');
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.text('El RUC debe tener 13 dígitos.'), findsOneWidget);
      expect(repo.calls, isEmpty);
      await vm.close();
    });

    testWidgets('crea y avisa con el restaurante creado', (tester) async {
      final vm = build();
      await pump(tester, vm);
      await tester.enterText(find.byKey(const Key('field_name')), 'Café Sol');
      await tester.enterText(
        find.byKey(const Key('field_ruc')),
        '1790012345001',
      );
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(repo.calls, ['createRestaurant']);
      expect(saved?.nombre, 'Café Sol');
      await vm.close();
    });

    testWidgets('editar parte de los datos actuales y usa PUT', (tester) async {
      final vm = build(editingId: 4);
      await pump(
        tester,
        vm,
        initial: const Restaurant(
          id: 4,
          nombre: 'Viejo',
          suspendido: false,
          membership: MembershipStatus.sinFecha,
          ruc: '1790012345001',
        ),
      );
      expect(find.text('Editar restaurante'), findsOneWidget);
      expect(find.text('Viejo'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('field_name')), 'Nuevo');
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(repo.calls, ['updateRestaurant4']);
      expect(find.text('Guardar cambios'), findsOneWidget);
      await vm.close();
    });

    testWidgets('el error del servidor (duplicado) se ve en el formulario', (
      tester,
    ) async {
      repo.failure = const ServerFailure(
        'Ya existe un restaurante con ese RUC',
      );
      final vm = build();
      await pump(tester, vm);
      await tester.enterText(find.byKey(const Key('field_name')), 'Café');
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(find.text('Ya existe un restaurante con ese RUC'), findsOneWidget);
      expect(saved, isNull);
      await vm.close();
    });

    testWidgets('el botón queda ocupado mientras envía', (tester) async {
      final gated = _GatedRepository();
      repo = gated;
      final vm = build();
      await pump(tester, vm);
      await tester.enterText(find.byKey(const Key('field_name')), 'Café');
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Un segundo toque mientras envía no vuelve a llamar al servidor.
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      gated.gate.complete();
      await tester.pumpAndSettle();
      expect(gated.calls, ['createRestaurant']);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await vm.close();
    });

    Future<void> openOnTop(WidgetTester tester) async {
      _bigScreen(tester);
      final vm = build();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const Key('open'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: vm,
                        child: RestaurantFormView(onSaved: (_) {}),
                      ),
                    ),
                  ),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open')));
      await tester.pumpAndSettle();
    }

    testWidgets('sin cambios sale sin preguntar', (tester) async {
      await openOnTop(tester);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsNothing);
      expect(find.byKey(const Key('open')), findsOneWidget);
    });

    testWidgets('con cambios pide confirmar: seguir o descartar', (
      tester,
    ) async {
      await openOnTop(tester);
      await tester.enterText(find.byKey(const Key('field_name')), 'Algo');
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar los cambios?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('discard_keep')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('field_name')), findsOneWidget);

      await navigator.maybePop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('discard_confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('field_name')), findsNothing);
      expect(find.byKey(const Key('open')), findsOneWidget);
    });
  });

  group('formulario de sucursal', () {
    PlatformBranch? saved;
    late BranchFormViewModel vm;

    Future<void> pump(WidgetTester tester, {LocationProvider? location}) async {
      _bigScreen(tester);
      tester0 = tester;
      saved = null;
      vm = BranchFormViewModel(CreateBranchUseCase(repo), restaurantId: 5);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: BranchFormView(
              onSaved: (b) => saved = b,
              locationProvider: location ?? FakeLocationProvider(),
              tileProvider: FakeTileProvider(),
              openUrl: _noUrl,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    String text(String key) => tester0
        .widget<TextField>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(TextField),
          ),
        )
        .controller!
        .text;

    testWidgets('mapa con atribución y campos obligatorios', (tester) async {
      await pump(tester);
      expect(find.byKey(const Key('location_picker')), findsOneWidget);
      expect(find.text('© OpenStreetMap'), findsOneWidget);
      expect(find.byKey(const Key('picker_marker')), findsNothing);
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.text('Ingresa el nombre de la sucursal.'), findsOneWidget);
      expect(find.text('Ingresa la dirección.'), findsOneWidget);
      await vm.close();
    });

    testWidgets('tocar el mapa coloca el marcador y llena las coordenadas', (
      tester,
    ) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('location_picker')));
      await tester.tap(find.byKey(const Key('location_picker')));
      // flutter_map espera para distinguir un toque de un doble toque.
      await tester.pump(const Duration(milliseconds: 500));
      expect(text('field_latitude'), isNotEmpty);
      expect(text('field_longitude'), isNotEmpty);
      expect(find.byKey(const Key('picker_marker')), findsOneWidget);
      await vm.close();
    });

    testWidgets('escribir las coordenadas mueve el marcador', (tester) async {
      await pump(tester);
      await tester.enterText(find.byKey(const Key('field_latitude')), '-0.85');
      await tester.enterText(find.byKey(const Key('field_longitude')), '-80.1');
      await tester.pump();
      expect(find.byKey(const Key('picker_marker')), findsOneWidget);
      await vm.close();
    });

    testWidgets('«Usar mi ubicación» pone la lectura y luego la más precisa', (
      tester,
    ) async {
      final location = FakeLocationProvider(const GeoPoint(-0.8, -80.2), const [
        GeoPoint(-0.81, -80.21),
      ]);
      await pump(tester, location: location);
      await tester.ensureVisible(find.byKey(const Key('use_my_location')));
      await tester.tap(find.byKey(const Key('use_my_location')));
      await tester.pumpAndSettle();
      expect(location.calls, 1);
      expect(text('field_latitude'), '-0.810000');
      expect(text('field_longitude'), '-80.210000');
      expect(find.byKey(const Key('picker_marker')), findsOneWidget);
      await vm.close();
    });

    testWidgets('sin permiso ni señal lo explica y no cambia nada', (
      tester,
    ) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('use_my_location')));
      await tester.tap(find.byKey(const Key('use_my_location')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('location_unavailable')), findsOneWidget);
      expect(text('field_latitude'), isEmpty);
      await vm.close();
    });

    testWidgets('crea con el restaurante y las coordenadas', (tester) async {
      await pump(tester);
      await tester.enterText(find.byKey(const Key('field_name')), 'Norte');
      await tester.enterText(find.byKey(const Key('field_address')), 'Calle 1');
      await tester.enterText(find.byKey(const Key('field_latitude')), '-0.85');
      await tester.enterText(find.byKey(const Key('field_longitude')), '-80.1');
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(
        repo.inputs.single,
        const BranchInput(
          restauranteId: 5,
          nombre: 'Norte',
          direccion: 'Calle 1',
          latitud: -0.85,
          longitud: -80.1,
        ),
      );
      expect(saved?.nombre, 'Norte');
      await vm.close();
    });

    testWidgets('error del servidor visible junto al botón', (tester) async {
      repo.failure = const ServerFailure(
        'Ya existe una sucursal con ese nombre',
      );
      await pump(tester);
      await tester.enterText(find.byKey(const Key('field_name')), 'Norte');
      await tester.enterText(find.byKey(const Key('field_address')), 'Calle 1');
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(
        find.text('Ya existe una sucursal con ese nombre'),
        findsOneWidget,
      );
      await vm.close();
    });
  });

  group('formulario de administrador', () {
    RestaurantAdmin? saved;
    late AdminFormViewModel vm;

    Future<void> pump(WidgetTester tester) async {
      _bigScreen(tester);
      saved = null;
      vm = AdminFormViewModel(
        CreateRestaurantAdminUseCase(repo),
        restaurantId: 5,
      );
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: vm,
            child: AdminFormView(onSaved: (a) => saved = a),
          ),
        ),
      );
    }

    Future<void> fill(
      WidgetTester tester, {
      String password = 'Abcdef1!',
    }) async {
      await tester.enterText(
        find.byKey(const Key('field_identification')),
        '1313',
      );
      await tester.enterText(find.byKey(const Key('field_names')), 'Ana');
      await tester.enterText(find.byKey(const Key('field_surnames')), 'Pérez');
      await tester.enterText(find.byKey(const Key('field_email')), 'ana@x.ec');
      await tester.enterText(find.byKey(const Key('field_password')), password);
    }

    testWidgets('el cargo es fijo, nunca superadmin, y hay requisitos', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Cargo: administrador del restaurante'), findsOneWidget);
      expect(find.textContaining('uperadmin'), findsNothing);
      expect(find.byType(DropdownButton<String>), findsNothing);
      expect(find.byKey(const Key('password_requirements')), findsOneWidget);
      await vm.close();
    });

    testWidgets('vacío marca los obligatorios y la contraseña', (tester) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.text('Ingresa la identificación.'), findsOneWidget);
      expect(find.text('Ingresa los nombres.'), findsOneWidget);
      expect(find.text('Ingresa los apellidos.'), findsOneWidget);
      expect(find.byKey(const Key('password_error')), findsOneWidget);
      expect(repo.calls, isEmpty);
      await vm.close();
    });

    testWidgets('crea el administrador con cargo y restaurante fijos', (
      tester,
    ) async {
      await pump(tester);
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      final input = repo.inputs.single as RestaurantAdminInput;
      expect(input.restauranteId, 5);
      expect(saved?.id, 55);
      await vm.close();
    });

    testWidgets('contraseña débil no se envía', (tester) async {
      await pump(tester);
      await fill(tester, password: 'abc');
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pump();
      expect(find.byKey(const Key('password_error')), findsOneWidget);
      expect(repo.calls, isEmpty);
      await vm.close();
    });

    testWidgets('correo duplicado del servidor se ve en pantalla', (
      tester,
    ) async {
      repo.failure = const ServerFailure(
        'El correo ya está registrado',
        statusCode: 409,
      );
      await pump(tester);
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('form_submit')));
      await tester.tap(find.byKey(const Key('form_submit')));
      await tester.pumpAndSettle();
      expect(find.text('El correo ya está registrado'), findsOneWidget);
      expect(saved, isNull);
      await vm.close();
    });
  });
}

/// Repositorio que no responde hasta abrir [gate] (para ver el envío en curso).
class _GatedRepository extends FakePlatformRepository {
  final gate = Completer<void>();

  @override
  Future<Result<Restaurant>> createRestaurant(RestaurantInput input) async {
    await gate.future;
    return super.createRestaurant(input);
  }
}

/// Último tester usado, para leer campos desde el ayudante `text`.
late WidgetTester tester0;
