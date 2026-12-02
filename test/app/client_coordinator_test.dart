import 'package:flutter_test/flutter_test.dart';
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
import 'package:sabor_politecnico/features/cart/domain/entities/order_mode.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/placed_order.dart';
import 'package:sabor_politecnico/features/cart/domain/repositories/cart_repository.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/cart_sync_usecases.dart';
import 'package:sabor_politecnico/features/cart/domain/usecases/place_order_usecase.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';

import '../helpers/branch_fixtures.dart';
import '../helpers/push_fakes.dart';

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
  Future<Result<PlacedOrder>> placeOrder(Cart cart, OrderMode mode) =>
      throw UnimplementedError();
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

    setUp(() async {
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
  });
}
