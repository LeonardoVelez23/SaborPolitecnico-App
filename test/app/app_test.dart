import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/repositories/branches_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';

import '../helpers/biometric_fakes.dart';
import '../helpers/branch_fixtures.dart';
import '../helpers/fake_tile_provider.dart';
import '../helpers/fake_token_storage.dart';
import '../helpers/menu_fixtures.dart';

class _MockGetMenu extends Mock implements GetMenuUseCase {}

/// El teléfono está junto a [_centro].
class _NearCentro implements LocationProvider {
  @override
  Future<GeoPoint?> currentPosition() async => const GeoPoint(-0.8460, -80.165);

  @override
  Stream<GeoPoint> refinedPositions() => const Stream.empty();
}

const _centro = Branch(
  id: 10,
  nombre: 'Centro',
  direccion: 'Calle Bolívar',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8462,
  longitud: -80.1652,
);

const _campus = Branch(
  id: 11,
  nombre: 'Campus',
  direccion: 'Campus ESPAM',
  restauranteId: 1,
  restauranteNombre: 'Sabor Politécnico',
  abierta: true,
  latitud: -0.8270,
  longitud: -80.1860,
);

/// Carrito guardado en el servidor.
class _FakeCartRepository implements CartRepository {
  _FakeCartRepository([this.cart = const Cart()]);

  final Cart cart;

  @override
  Future<Result<Cart>> loadCart() async => Success(cart);

  @override
  Future<Result<void>> saveCart(Cart cart) async => const Success(null);

  @override
  Future<Result<PlacedOrder>> placeOrder(
    Cart cart,
    OrderMode mode, {
    DateTime? pickupAt,
    int? direccionId,
  }) => throw UnimplementedError();

  @override
  Future<Result<DeliveryQuote>> quoteDelivery({
    required int sucursalId,
    required int direccionId,
    required double subtotal,
  }) => throw UnimplementedError();
}

/// Como [testWidgets], pero al final cierra la sesión para cancelar sus
/// temporizadores de vencimiento e inactividad.
void appTest(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await sl<SessionCubit>().close();
    });

void main() {
  tearDown(sl.reset);

  Future<void> startApp(WidgetTester tester, {String? token}) async {
    configureDependencies(
      tokenStorage: FakeTokenStorage(token),
      biometricAuthenticator: FakeBiometricAuthenticator(available: false),
      biometricStorage: FakeBiometricStorage(),
      mapTileProvider: FakeTileProvider.new,
    );
    _useFakeBranches();
    await tester.pumpWidget(const SaborPolitecnicoApp());
    final session = sl<SessionCubit>();
    await (token == null ? session.restore() : session.start(token));
    await tester.pumpAndSettle();
  }

  appTest('sin sesión abre el login', (tester) async {
    await startApp(tester);

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest('con sesión abre Locales y la barra sigue el orden esperado', (
    tester,
  ) async {
    await startApp(tester, token: 'jwt');

    expect(find.widgetWithText(AppBar, 'Locales'), findsOneWidget);
    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final labels = [
      for (final d in navBar.destinations.cast<NavigationDestination>())
        d.label,
    ];
    expect(labels, ['Locales', 'Menú', 'Carrito', 'Pedidos', 'Perfil']);
    expect(navBar.selectedIndex, 0);

    await tester.tap(find.text('Menú'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sabor Politécnico'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Principal'), findsOneWidget);
  });

  appTest('la barra inferior cambia de pestaña', (tester) async {
    await startApp(tester, token: 'jwt');

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Perfil'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Términos y condiciones'), 200);
    expect(find.text('Términos y condiciones'), findsOneWidget);
  });

  appTest('desde el login se abre el registro', (tester) async {
    await startApp(tester);

    await tester.ensureVisible(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login_register')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Crear cuenta'), findsOneWidget);
  });

  appTest('cerrar sesión desde el perfil vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile_logout')),
      200,
    );
    // Que quede por encima de la barra inferior.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest('cerrar sesión vuelve al login', (tester) async {
    await startApp(tester, token: 'jwt');

    await sl<SessionCubit>().end();
    await tester.pumpAndSettle();

    expect(find.text('¡Bienvenido de nuevo!'), findsOneWidget);
  });

  appTest(
    'Elegir un local desde Locales selecciona la sucursal y abre su menú',
    (tester) async {
      configureDependencies(
        tokenStorage: FakeTokenStorage('jwt'),
        biometricAuthenticator: FakeBiometricAuthenticator(available: false),
        biometricStorage: FakeBiometricStorage(),
        mapTileProvider: FakeTileProvider.new,
      );
      final repository = FakeBranchesRepository(branches: [principal, norte]);
      _useFakeBranches(repository);
      final getMenu = _MockGetMenu();
      when(() => getMenu(any())).thenAnswer(
        (_) async => Success(
          Menu(
            categories: const [almuerzos],
            products: [product(id: 7, nombre: 'Seco de pollo')],
          ),
        ),
      );
      sl
        ..unregister<GetMenuUseCase>()
        ..registerSingleton<GetMenuUseCase>(getMenu);
      await tester.pumpWidget(const SaborPolitecnicoApp());
      await sl<SessionCubit>().start('jwt');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Locales'), findsOneWidget);
      final chooseNorte = find.byKey(const Key('location_choose_2'));
      await tester.ensureVisible(chooseNorte);
      await tester.pumpAndSettle();
      await tester.tap(chooseNorte);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Norte'), findsOneWidget);
      // Norte está cerrada: se avisa, pero el menú se puede ver.
      expect(find.textContaining('está cerrada ahora'), findsOneWidget);
      expect(find.text('Seco de pollo'), findsOneWidget);
      verify(() => getMenu(2)).called(1);
      expect(repository.savedId, 2);
    },
  );

  Future<FakeBranchesRepository> startNearby(
    WidgetTester tester, {
    Cart cart = const Cart(),
  }) async {
    configureDependencies(
      tokenStorage: FakeTokenStorage('jwt'),
      biometricAuthenticator: FakeBiometricAuthenticator(available: false),
      biometricStorage: FakeBiometricStorage(),
      locationProvider: _NearCentro(),
      mapTileProvider: FakeTileProvider.new,
    );
    final repository = FakeBranchesRepository(
      branches: [_campus, _centro],
      savedId: 11,
    );
    _useFakeBranches(repository);
    sl
      ..unregister<CartRepository>()
      ..registerSingleton<CartRepository>(_FakeCartRepository(cart));
    await tester.pumpWidget(const SaborPolitecnicoApp());
    await sl<SessionCubit>().start('jwt');
    await tester.pumpAndSettle();
    return repository;
  }

  appTest('al iniciar sesión abre Locales con la más cercana sin SnackBar', (
    tester,
  ) async {
    final repository = await startNearby(tester);

    expect(find.widgetWithText(AppBar, 'Locales'), findsOneWidget);
    expect(repository.savedId, 10);
    expect(find.textContaining('Te asignamos'), findsNothing);
    expect(find.text('Más cercano'), findsOneWidget);
    expect(find.text('a 30 m'), findsOneWidget);
  });

  appTest(
    'si el carrito es de otra sucursal, manda el carrito y confirma al cambiar',
    (tester) async {
      final repository = await startNearby(
        tester,
        cart: const Cart([
          CartItem(
            product: CartProduct(
              id: 7,
              nombre: 'Seco de pollo',
              precio: 3.5,
              stock: 10,
              sucursalId: 11,
            ),
            cantidad: 1,
          ),
        ]),
      );

      expect(repository.savedId, 11);
      expect(find.textContaining('Te asignamos'), findsNothing);

      await tester.tap(find.text('Menú'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Campus'), findsOneWidget);

      await tester.tap(find.text('Locales'));
      await tester.pumpAndSettle();
      final chooseCentro = find.byKey(const Key('location_choose_10'));
      await tester.ensureVisible(chooseCentro);
      await tester.pumpAndSettle();
      await tester.tap(chooseCentro);
      await tester.pumpAndSettle();
      expect(find.text('¿Cambiar de sucursal?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repository.savedId, 11);
    },
  );

  appTest('agregar desde el menú suma en el carrito', (tester) async {
    configureDependencies(
      tokenStorage: FakeTokenStorage('jwt'),
      biometricAuthenticator: FakeBiometricAuthenticator(available: false),
      biometricStorage: FakeBiometricStorage(),
      mapTileProvider: FakeTileProvider.new,
    );
    final getMenu = _MockGetMenu();
    _useFakeBranches();
    when(() => getMenu(any())).thenAnswer(
      (_) async => Success(
        Menu(
          categories: const [almuerzos],
          products: [product(id: 7, nombre: 'Seco de pollo')],
        ),
      ),
    );
    sl
      ..unregister<GetMenuUseCase>()
      ..registerSingleton<GetMenuUseCase>(getMenu);
    await tester.pumpWidget(const SaborPolitecnicoApp());
    await sl<SessionCubit>().start('jwt');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Menú'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_to_cart_7')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cart_badge')), findsWidgets);
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.text('Carrito'));
    await tester.pumpAndSettle();
    expect(find.text('Seco de pollo'), findsOneWidget);
    expect(find.byKey(const Key('cart_place_order')), findsOneWidget);
  });
}

/// Una sola sucursal: el menú la muestra sin pedir elegir (RF-37).
void _useFakeBranches([FakeBranchesRepository? repository]) => sl
  ..unregister<BranchesRepository>()
  ..registerSingleton<BranchesRepository>(
    repository ?? FakeBranchesRepository(),
  );
