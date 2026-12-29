import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/menu.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/reorder.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sabor_politecnico/app/coordinators/reorder_usecase.dart';
import 'package:sabor_politecnico/app/coordinators/client_coordinator.dart';
import 'package:sabor_politecnico/app/coordinators/menu_cart_mapper.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/push/catalog_topic_preferences.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/switch_branch_usecase.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/delivery_quote.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/domain/usecases/get_menu_usecase.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';

import '../helpers/branch_fixtures.dart';
import '../helpers/push_fakes.dart';

class _MockMenu extends Mock implements GetMenuUseCase {}

class _RecordingCrashReporter extends NoopCrashReporter {
  final keys = <String, Object>{};

  @override
  Future<void> setKey(String key, Object value) async {
    keys[key] = value;
  }
}

class _FakeCartRepo implements CartRepository {
  const _FakeCartRepo();

  @override
  Future<Result<Cart>> loadCart() async => const Success(Cart());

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

void main() {
  group('toCartProduct', () {
    test('proyecta los campos que el carrito usa desde Product', () {
      const product = Product(
        id: 7,
        codigo: 'P7',
        nombre: 'Seco de pollo',
        precio: 3.75,
        stock: 12,
        disponible: true,
        categoriaId: 1,
        imagenCodigo: 'seco_de_pollo',
        imageUrl: 'https://cdn.example.com/productos/seco.webp',
        sucursalId: 2,
      );

      expect(
        toCartProduct(product),
        const CartProduct(
          id: 7,
          nombre: 'Seco de pollo',
          precio: 3.75,
          stock: 12,
          imagenCodigo: 'seco_de_pollo',
          imageUrl: 'https://cdn.example.com/productos/seco.webp',
          sucursalId: 2,
        ),
      );
    });
  });

  group('ClientCoordinator', () {
    late FakePushMessaging push;
    late _RecordingCrashReporter crashReporter;
    late ClientCoordinator coordinator;
    late FakeBranchesRepository branchRepo;
    late BranchViewModel branches;
    late CartViewModel cart;
    late _MockMenu menu;

    setUp(() async {
      menu = _MockMenu();
      push = FakePushMessaging();
      crashReporter = _RecordingCrashReporter();
      final prefs = StoreCatalogTopicPreferences(MemoryKeyValueStore());
      final catalogSync = CatalogSync(push, prefs);
      final pushNotifications = PushNotifications(
        push,
        FakeDevicesRepository(),
        MemoryPushPreferences(),
      );
      coordinator = ClientCoordinator(
        switchBranch: const SwitchBranchUseCase(),
        reorder: ReorderUseCase(menu),
        catalogSync: catalogSync,
        crashReporter: crashReporter,
        pushNotifications: pushNotifications,
      );
      branchRepo = FakeBranchesRepository(
        branches: [principal, norte],
        savedId: 1,
      );
      final (load, save) = branchUseCases(branchRepo);
      branches = BranchViewModel(load, save);
      await branches.load();

      final cartRepo = _FakeCartRepo();
      cart = CartViewModel(
        PlaceOrderUseCase(cartRepo),
        LoadCartUseCase(cartRepo),
        SaveCartUseCase(cartRepo),
      );
    });

    tearDown(() async {
      await branches.close();
      await cart.close();
    });

    test(
      'onBranchSelected suscribe el topic FCM y registra la clave técnica',
      () async {
        coordinator.onBranchSelected(2);
        await Future<void>.delayed(Duration.zero);

        expect(push.subscribedTopics, ['sucursal_2']);
        expect(crashReporter.keys[CrashKeys.branch], 2);
      },
    );

    test(
      'followCart cambia a la sucursal del carrito si ya cargaron las sucursales',
      () async {
        cart.add(
          const CartProduct(
            id: 7,
            nombre: 'Seco de pollo',
            precio: 3.5,
            stock: 10,
            sucursalId: 2,
          ),
        );
        coordinator.followCart(cart: cart, branches: branches);
        await Future<void>.delayed(Duration.zero);

        expect(branches.state.selected, norte);
      },
    );

    test(
      'chooseBranch vacía el carrito al confirmar cambio con otra sucursal',
      () async {
        cart.add(
          const CartProduct(
            id: 7,
            nombre: 'Seco de pollo',
            precio: 3.5,
            stock: 10,
            sucursalId: 1,
          ),
        );

        final changed = await coordinator.chooseBranch(
          branch: norte,
          branches: branches,
          cart: cart,
          confirmClearCart: () async => true,
        );

        expect(changed, isTrue);
        expect(cart.state.cart.isEmpty, isTrue);
        expect(branches.state.selected, norte);
        expect(branchRepo.savedId, 2);
      },
    );

    test('branchDisplayName formatea Restaurante · Sucursal', () {
      expect(
        coordinator.branchDisplayName(branches, 2),
        'Sabor Politécnico · Norte',
      );
      expect(coordinator.branchDisplayName(branches, 99), isNull);
    });

    group('reorder («Pedir de nuevo»)', () {
      Product dish(int id, String name, {double price = 4, int stock = 10}) =>
          Product(
            id: id,
            codigo: 'P$id',
            nombre: name,
            precio: price,
            stock: stock,
            disponible: true,
            categoriaId: 1,
            sucursalId: 1,
          );

      Order order({int? branchId = 1}) => Order(
        id: 9,
        createdAt: DateTime(2026, 12, 8, 12),
        modalidad: OrderModality.enLinea,
        estado: OrderStatus.entregado,
        total: 12,
        place: branchId == null
            ? null
            : OrderPlace(
                restaurante: 'Sabor Politécnico',
                sucursal: 'Principal',
                sucursalId: branchId,
              ),
        lines: const [
          OrderLine(
            productoId: 1,
            nombre: 'Seco',
            cantidad: 2,
            precioUnitario: 4,
            subtotal: 8,
            nota: 'sin cebolla',
          ),
          OrderLine(
            productoId: 2,
            nombre: 'Jugo',
            cantidad: 5,
            precioUnitario: 1,
            subtotal: 5,
          ),
          OrderLine(
            productoId: 3,
            nombre: 'Postre',
            cantidad: 1,
            precioUnitario: 2,
            subtotal: 2,
          ),
          OrderLine(
            productoId: 4,
            nombre: 'Café',
            cantidad: 1,
            precioUnitario: 1,
            subtotal: 1,
          ),
        ],
      );

      void menuReturns(List<Product> products) =>
          when(() => menu(any())).thenAnswer(
            (_) async =>
                Success(Menu(categories: const [], products: products)),
          );

      Future<Result<bool>> run({
        Order? pedido,
        Future<bool> Function()? confirm,
      }) => coordinator.reorder(
        order: pedido ?? order(),
        branches: branches,
        cart: cart,
        confirmClearCart: confirm ?? () async => true,
      );

      test('llena el carrito: omite agotados e inexistentes, ajusta al stock, '
          'avisa del precio y conserva las notas', () async {
        menuReturns([
          dish(1, 'Seco', price: 4.5),
          dish(2, 'Jugo', price: 1, stock: 3),
          dish(3, 'Postre', stock: 0),
        ]);

        final result = await run();

        expect(result, const Success(true));
        verify(() => menu(1)).called(1);
        final items = cart.state.cart.items;
        expect(items.map((i) => (i.product.id, i.cantidad)), [(1, 2), (2, 3)]);
        expect(items.first.nota, 'sin cebolla');
        expect(
          cart.state.reorderNotice,
          const ReorderNotice(
            added: 2,
            unavailable: ['Postre', 'Café'],
            priceChanged: ['Seco'],
            adjusted: ['Jugo'],
          ),
        );
        // El menú sigue la sucursal del pedido.
        await Future<void>.delayed(Duration.zero);
        expect(branches.state.selected, principal);
      });

      test(
        'con un carrito de otra sucursal pide confirmar y lo reemplaza',
        () async {
          menuReturns([dish(1, 'Seco')]);
          cart.add(
            const CartProduct(
              id: 50,
              nombre: 'Otro',
              precio: 1,
              stock: 5,
              sucursalId: 2,
            ),
          );

          final cancelled = await run(confirm: () async => false);
          expect(cancelled, const Success(false));
          expect(cart.state.cart.items.single.product.id, 50);

          final done = await run(confirm: () async => true);
          expect(done, const Success(true));
          expect(cart.state.cart.items.map((i) => i.product.id), [1]);
        },
      );

      test(
        'del mismo carrito suma las cantidades sin pedir confirmar',
        () async {
          menuReturns([dish(1, 'Seco')]);
          cart.add(toCartProduct(dish(1, 'Seco')));
          var asked = false;

          await run(
            confirm: () async {
              asked = true;
              return true;
            },
          );

          expect(asked, isFalse);
          expect(cart.state.cart.quantityOf(1), 3);
        },
      );

      test('si nada está disponible, falla sin tocar el carrito', () async {
        menuReturns([dish(9, 'Otro')]);

        final result = await run();

        expect((result as Failed).failure.code, MessageCode.reorderNothing);
        expect(cart.state.cart.isEmpty, isTrue);
      });

      test('sin red devuelve el error para reintentar', () async {
        when(
          () => menu(any()),
        ).thenAnswer((_) async => const Failed(NetworkFailure('sin red')));

        final result = await run();

        expect((result as Failed).failure, isA<NetworkFailure>());
        expect(cart.state.cart.isEmpty, isTrue);
      });

      test('sin sucursal en el pedido falla', () async {
        final result = await run(pedido: order(branchId: null));
        expect(result, isA<Failed<bool>>());
        verifyNever(() => menu(any()));
      });
    });

    test('pickupInfo usa el horario y el tiempo estimado de la sucursal', () {
      final info = coordinator.pickupInfo(branches, 1);
      expect(info.isOpenNow, isTrue);
      expect(info.isOpenAt, isNull);
      expect(coordinator.pickupInfo(branches, 2).isOpenNow, isFalse);
      expect(coordinator.pickupInfo(branches, 99).isOpenNow, isTrue);
    });
  });
}
