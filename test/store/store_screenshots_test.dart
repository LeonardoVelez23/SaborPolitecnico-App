// Capturas para la ficha de Google Play (docs/store/play/screenshots/).
//
// No corre en la suite normal: se salta si no está STORE_SCREENSHOTS=1.
// Para regenerarlas: `tool/store_screenshots.sh` (descarga Inter y ejecuta
// este archivo con --update-goldens).
@Tags(['store'])
library;

import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_state.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_title.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/add_to_cart_button.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/category.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_state.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';
import 'package:sabor_politecnico/features/orders/data/models/order_model.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_state.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';

import '../helpers/fake_tile_provider.dart';

class _Menu extends MockCubit<MenuState> implements MenuViewModel {
  _Menu(MenuState state) {
    whenListen(this, const Stream<MenuState>.empty(), initialState: state);
  }
}

class _Branches extends MockCubit<BranchState> implements BranchViewModel {
  _Branches(BranchState state) {
    whenListen(this, const Stream<BranchState>.empty(), initialState: state);
  }
}

class _Cart extends MockCubit<CartState> implements CartViewModel {
  _Cart(CartState state) {
    whenListen(this, const Stream<CartState>.empty(), initialState: state);
  }
}

class _Orders extends MockCubit<OrdersState> implements OrdersViewModel {
  _Orders(OrdersState state) {
    whenListen(this, const Stream<OrdersState>.empty(), initialState: state);
  }
}

class _Profile extends MockCubit<ProfileState> implements ProfileViewModel {
  _Profile(ProfileState state) {
    whenListen(this, const Stream<ProfileState>.empty(), initialState: state);
  }
}

class _Login extends MockCubit<LoginState> implements LoginViewModel {
  _Login(LoginState state) {
    whenListen(this, const Stream<LoginState>.empty(), initialState: state);
  }
}

class _Social extends MockCubit<SocialLoginState>
    implements SocialLoginViewModel {
  _Social(SocialLoginState state) {
    whenListen(
      this,
      const Stream<SocialLoginState>.empty(),
      initialState: state,
    );
  }
}

/// Teléfono de 1080 × 1920 px (9:16) a 2,625 de densidad: 411 × 731 dp.
const _physical = Size(1080, 1920);
const _ratio = 2.625;

/// Lunes 1 de diciembre de 2026, 12:30: los locales con horario están
/// abiertos.
final _now = DateTime(2026, 12, 1, 12, 30);

const _horario = BranchSchedule({
  1: [ScheduleRange(openMinutes: 7 * 60, closeMinutes: 16 * 60)],
  2: [ScheduleRange(openMinutes: 7 * 60, closeMinutes: 16 * 60)],
  3: [ScheduleRange(openMinutes: 7 * 60, closeMinutes: 16 * 60)],
  4: [ScheduleRange(openMinutes: 7 * 60, closeMinutes: 16 * 60)],
  5: [ScheduleRange(openMinutes: 7 * 60, closeMinutes: 16 * 60)],
});

const _branches = [
  Branch(
    id: 1,
    nombre: 'Principal',
    direccion: 'Campus Politécnico, Calceta',
    restauranteId: 1,
    restauranteNombre: 'Sabor Politécnico',
    abierta: true,
    latitud: -0.8462,
    longitud: -80.1652,
    horario: _horario,
  ),
  Branch(
    id: 2,
    nombre: 'Centro',
    direccion: 'Calle Bolívar y Ricaurte, Calceta',
    restauranteId: 2,
    restauranteNombre: 'Café del Parque',
    abierta: true,
    latitud: -0.8402,
    longitud: -80.1675,
    horario: _horario,
  ),
  Branch(
    id: 3,
    nombre: 'Malecón',
    direccion: 'Malecón y calle Sucre, Calceta',
    restauranteId: 3,
    restauranteNombre: 'Parrilla La Manabita',
    abierta: false,
    latitud: -0.8431,
    longitud: -80.1618,
  ),
];

Product _p(
  int id,
  String nombre,
  double precio,
  String imagen, {
  int categoriaId = 1,
  int stock = 20,
}) => Product(
  id: id,
  codigo: 'P$id',
  nombre: nombre,
  precio: precio,
  stock: stock,
  disponible: true,
  categoriaId: categoriaId,
  sucursalId: 1,
  imagenCodigo: imagen,
);

final _products = [
  _p(1, 'Bandeja paisa', 6.5, 'bandeja_paisa'),
  _p(2, 'Lomo saltado criollo', 5.75, 'lomo_saltado_criollo'),
  _p(3, 'Seco de chivo tradicional', 5.5, 'seco_de_chivo_tradicional'),
  _p(
    4,
    'Pollo a la plancha con champiñones',
    5.25,
    'pollo_a_la_plancha_con_champinones',
  ),
  _p(
    5,
    'Jugo natural de maracuyá',
    1.5,
    'jugo_natural_de_maracuya',
    categoriaId: 2,
  ),
  _p(
    6,
    'Tres leches de maracuyá',
    2.25,
    'tres_leches_de_maracuya',
    categoriaId: 3,
    stock: 0,
  ),
];

const _categories = [
  Category(id: 1, nombre: 'Almuerzos'),
  Category(id: 2, nombre: 'Bebidas'),
  Category(id: 3, nombre: 'Postres'),
];

CartProduct _cp(Product p) => CartProduct(
  id: p.id,
  nombre: p.nombre,
  precio: p.precio,
  stock: p.stock,
  imagenCodigo: p.imagenCodigo,
  sucursalId: 1,
);

final _cartState = CartState(
  cart: Cart([
    CartItem(product: _cp(_products[0]), cantidad: 2),
    CartItem(product: _cp(_products[1]), cantidad: 1),
    CartItem(product: _cp(_products[4]), cantidad: 3),
  ]),
);

Map<String, dynamic> _detalle(int id, Product p, int cantidad) => {
  'id': id,
  'cantidad': cantidad,
  'precio_unitario': p.precio,
  'subtotal': p.precio * cantidad,
  'producto': {'id': p.id, 'nombre': p.nombre, 'imagen_codigo': p.imagenCodigo},
};

final _ordersState = OrdersState(
  status: OrdersStatus.ready,
  orders: [
    OrderModel.fromJson({
      'id': 128,
      'fecha': '2026-12-01',
      'hora': '12:24:00',
      'modalidad': 'en línea',
      'estado': 'en preparación',
      'valor_total': 23.25,
      'sucursal': {
        'id': 1,
        'nombre': 'Principal',
        'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
      },
      'detalles': [
        _detalle(1, _products[0], 2),
        _detalle(2, _products[1], 1),
        _detalle(3, _products[4], 3),
      ],
      'pago': null,
    }),
  ],
);

const _profile = UserProfile(
  identificacion: '1312345678',
  nombres: 'Ana María',
  apellidos: 'Mera Zambrano',
  correo: 'ana.mera@example.com',
  telefono: '0987654321',
);

/// Barra inferior del cliente, igual que `MainShell` (que necesita
/// go_router): Locales · Menú · Carrito · Pedidos · Perfil.
class _Shell extends StatelessWidget {
  const _Shell({required this.selected, required this.child});

  final int selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartViewModel, int>(
      (vm) => vm.state.cart.unidades,
    );
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.location_on_outlined),
            selectedIcon: const Icon(Icons.location_on),
            label: context.l10n.navLocations,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_menu_outlined),
            selectedIcon: const Icon(Icons.restaurant_menu),
            label: context.l10n.navMenu,
          ),
          NavigationDestination(
            icon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              child: const Icon(Icons.shopping_cart),
            ),
            label: context.l10n.navCart,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: context.l10n.navOrdersTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: context.l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

Widget _client(int tab, Widget child) => BlocProvider<CartViewModel>.value(
  value: _Cart(_cartState),
  child: _Shell(selected: tab, child: child),
);

final _screens = <String, Widget Function()>{
  '01_locales': () => _client(
    0,
    MultiBlocProvider(
      providers: [
        BlocProvider<BranchViewModel>.value(
          value: _Branches(
            BranchState(
              status: BranchStatus.ready,
              branches: _branches,
              selected: _branches.first,
              userLocation: const GeoPoint(-0.8455, -80.1648),
              distances: const {1: 120, 2: 680, 3: 470},
            ),
          ),
        ),
        BlocProvider(create: (_) => LocationsViewModel()),
      ],
      child: LocationsView(
        onChoose: (_) async {},
        tileProvider: FakeTileProvider(),
        now: _now,
      ),
    ),
  ),
  '02_menu': () => _client(
    1,
    BlocProvider<MenuViewModel>.value(
      value: _Menu(
        MenuState(
          status: MenuStatus.ready,
          categories: _categories,
          products: _products,
        ),
      ),
      child: MenuView(
        title: BranchTitle(branch: _branches.first, onTap: () {}),
        productAction: (p) => AddToCartButton(product: _cp(p)),
      ),
    ),
  ),
  '03_carrito': () => _client(
    2,
    CartView(branchNameOf: (_) => 'Sabor Politécnico · Principal'),
  ),
  '04_pedido': () => _client(
    3,
    BlocProvider<OrdersViewModel>.value(
      value: _Orders(_ordersState),
      child: const OrderDetailView(orderId: 128),
    ),
  ),
  '05_perfil': () => _client(
    4,
    BlocProvider<ProfileViewModel>.value(
      value: _Profile(
        const ProfileState(status: ProfileStatus.ready, profile: _profile),
      ),
      child: const ProfileView(),
    ),
  ),
  '06_login': () => BlocProvider<LoginViewModel>.value(
    value: _Login(const LoginState(biometricEnabled: true)),
    child: LoginView(
      social: BlocProvider<SocialLoginViewModel>.value(
        value: _Social(
          const SocialLoginState(providers: [SocialProvider.google]),
        ),
        child: const SocialSignInSection(),
      ),
    ),
  ),
};

/// Inter (la fuente de la app, que google_fonts descarga en tiempo de
/// ejecución) desde `STORE_FONTS_DIR`, registrada con los nombres que usa
/// google_fonts; y los íconos de Material del SDK de Flutter.
Future<void> _loadFonts() async {
  final dir = Platform.environment['STORE_FONTS_DIR'] ?? 'build/store_fonts';
  const weights = {
    'Regular': FontWeight.w400,
    'Medium': FontWeight.w500,
    'SemiBold': FontWeight.w600,
    'Bold': FontWeight.w700,
    'ExtraBold': FontWeight.w800,
  };
  for (final family in [
    'Inter_regular',
    'Inter_500',
    'Inter_600',
    'Inter_700',
    'Inter_800',
  ]) {
    final loader = FontLoader(family);
    for (final name in weights.keys) {
      final bytes = File('$dir/Inter-$name.ttf').readAsBytes();
      loader.addFont(bytes.then(ByteData.sublistView));
    }
    await loader.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    const sdk = 'bin/cache/artifacts/material_fonts';
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        File(
          '$root/$sdk/MaterialIcons-Regular.otf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    await icons.load();
    // Algunos widgets de Material (p. ej. el número del Badge) usan la
    // fuente por defecto del sistema.
    final roboto = FontLoader('Roboto');
    for (final name in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(
        File(
          '$root/$sdk/Roboto-$name.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
  }
}

/// Decodifica de verdad las fotos y el logo de Google (fuera del reloj falso
/// de las pruebas) para que salgan en la captura.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = element.widget as Image;
      await precacheImage(image.image, element);
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump(const Duration(milliseconds: 600));
}

/// El tema de la app. El número del Badge no fija fuente y en el teléfono
/// sale con la del sistema (Roboto); en las pruebas no hay fuente por
/// defecto, así que se indica aquí.
final _theme = AppTheme.light.copyWith(
  badgeTheme: AppTheme.light.badgeTheme.copyWith(
    textStyle: const TextStyle(
      fontFamily: 'Roboto',
      fontWeight: FontWeight.w700,
    ),
  ),
);

void main() {
  final enabled = Platform.environment['STORE_SCREENSHOTS'] == '1';

  setUpAll(() async {
    if (enabled) await _loadFonts();
  });

  for (final MapEntry(key: name, value: build) in _screens.entries) {
    testWidgets('captura $name', skip: !enabled, (tester) async {
      // flutter_test dibuja las sombras como bordes negros; aquí, reales.
      debugDisableShadows = false;
      addTearDown(tester.view.reset);
      tester.view
        ..devicePixelRatio = _ratio
        ..physicalSize = _physical;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: build(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await _settleImages(tester);
      await _settleImages(tester);

      try {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../../docs/store/play/screenshots/$name.png'),
        );
      } finally {
        // Antes de que la prueba termine: el framework exige el valor
        // original al verificar sus invariantes.
        debugDisableShadows = true;
      }
    });
  }
}
