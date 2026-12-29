import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/routes/auth_routes.dart';
import 'package:sabor_politecnico/app/router/routes/client_routes.dart';
import 'package:sabor_politecnico/app/router/routes/staff_routes.dart';
import 'package:sabor_politecnico/app/router/stream_listenable.dart';
import 'package:sabor_politecnico/app/shell/catalog_auto_refresh.dart';
import 'package:sabor_politecnico/app/shell/main_shell.dart';
import 'package:sabor_politecnico/app/shell/staff_push_listener.dart';
import 'package:sabor_politecnico/app/shell/staff_shell.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_offer_listener.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/push_notifications_listener.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/orders_auto_refresh.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/payment_page.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_auto_refresh.dart';

/// Fábricas de cada zona de rutas inyectadas desde `lib/app/di/injection.dart`.
class AppRouterDependencies {
  const AppRouterDependencies({
    required this.auth,
    required this.client,
    required this.staff,
  });

  final AuthRouteFactories auth;
  final ClientRouteFactories client;
  final StaffRouteFactories staff;
}

/// [updateRequired] dice si la versión instalada es menor que la mínima de
/// Remote Config (RF-52); se consulta en cada redirección.
GoRouter createRouter(
  SessionCubit session, {
  required AppRouterDependencies dependencies,
  bool Function() updateRequired = _never,
}) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: StreamListenable(session.stream),
  redirect: (context, state) => redirectFor(
    session.state,
    state.matchedLocation,
    user: session.user,
    updateRequired: updateRequired(),
  ),
  routes: [
    ...authRoutes(session: session, factories: dependencies.auth),
    _staffShell(session, dependencies.staff),
    _clientShell(dependencies.client),
  ],
);

StatefulShellRoute _clientShell(ClientRouteFactories factories) {
  final coordinator = factories.coordinator;
  return StatefulShellRoute.indexedStack(
    // Carrito y Mis pedidos viven mientras dura la sesión (al cerrarla se
    // descartan). El carrito se recupera del servidor. Al enviar un pedido,
    // Mis pedidos se recarga.
    builder: (context, state, shell) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => factories.createBranch()..load()),
        BlocProvider(create: (_) => factories.createMenu()),
        BlocProvider(create: (_) => factories.createCart()..load()),
        BlocProvider(create: (_) => factories.createDeliveryQuote()),
        BlocProvider(create: (_) => factories.createAddresses()..load()),
        BlocProvider(create: (_) => factories.createFavorites()..load()),
        BlocProvider(create: (_) => factories.createOrders()..load()),
        BlocProvider(create: (_) => factories.createProfile()..load()),
        // Las pantallas del cliente se crean en cada inicio de sesión:
        // ahí se ofrece activar la huella (RF-35).
        BlocProvider(create: (_) => factories.createBiometricOffer()..check()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<CartViewModel, CartState>(
            listenWhen: (a, b) =>
                b.status == CartStatus.placed && a.placedOrder != b.placedOrder,
            listener: (context, _) => coordinator.onOrderPlaced(
              orders: context.read<OrdersViewModel>(),
              askPushPermission: (push) =>
                  maybeAskForPushPermission(context, push),
            ),
          ),
          // Un carrito guardado (quizá desde otro teléfono) manda: el menú
          // muestra la sucursal de sus productos (RF-39).
          BlocListener<CartViewModel, CartState>(
            listenWhen: (a, b) => a.cart.sucursalId != b.cart.sucursalId,
            listener: (context, _) => coordinator.followCart(
              cart: context.read<CartViewModel>(),
              branches: context.read<BranchViewModel>(),
            ),
          ),
          BlocListener<BranchViewModel, BranchState>(
            listenWhen: (a, b) => a.status != b.status,
            listener: (context, _) => coordinator.followCart(
              cart: context.read<CartViewModel>(),
              branches: context.read<BranchViewModel>(),
            ),
          ),
          // Topic FCM `sucursal_<id>` y clave técnica para reportes de fallos.
          BlocListener<BranchViewModel, BranchState>(
            listenWhen: (a, b) => a.selected?.id != b.selected?.id,
            listener: (context, state) {
              if (state.selected case final branch?) {
                coordinator.onBranchSelected(branch.id);
              }
            },
          ),
        ],
        child: BiometricOfferListener(
          // Primero se responde el permiso de ubicación (lo pide la carga de
          // sucursales); después, la huella.
          waitFor: (context) =>
              coordinator.beforeBiometricOffer(context.read<BranchViewModel>()),
          child: OrdersAutoRefresh(
            child: Builder(
              builder: (context) => PaymentReturnListener(
                closePage: factories.urlLauncher.closeInAppBrowser,
                onReturn: () {
                  // El enlace ya abre el resultado: no repetirlo al volver.
                  context.read<OrdersViewModel>()
                    ..takeAwaitedPayment()
                    ..load();
                },
                onResume: () {
                  final id = context
                      .read<OrdersViewModel>()
                      .takeAwaitedPayment();
                  if (id != null) context.go(AppRoutes.paymentResult(id));
                },
                child: PushNotificationsListener(
                  push: coordinator.pushNotifications,
                  // Un aviso con la app abierta: Mis pedidos se recarga
                  // (también el detalle que esté a la vista).
                  onMessage: () => context.read<OrdersViewModel>().load(),
                  child: CatalogAutoRefresh(
                    catalogSync: coordinator.catalogSync,
                    currentBranchId: () =>
                        context.read<BranchViewModel>().state.selected?.id,
                    onCatalogPush: () => coordinator.onCatalogPush(
                      menu: context.read<MenuViewModel>(),
                      branches: context.read<BranchViewModel>(),
                    ),
                    onResume: () => coordinator.onAppResumed(
                      menu: context.read<MenuViewModel>(),
                      branches: context.read<BranchViewModel>(),
                    ),
                    child: MainShell(navigationShell: shell),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    branches: clientBranches(factories),
  );
}

/// Pantallas del personal (M9). Las ramas siguen el orden de [StaffTab];
/// el redirect impide entrar a las que el rol no tiene.
StatefulShellRoute _staffShell(
  SessionCubit session,
  StaffRouteFactories factories,
) => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) {
    final user = session.user;
    final role = StaffRole.of(user?.rol, cargo: user?.cargo);
    // El redirect ya sacó a quien no es personal.
    if (user == null || role == null) return const SizedBox.shrink();
    final actor = StaffActor(
      id: user.id,
      role: role,
      sucursalId: user.sucursalId,
    );
    final branchId = user.sucursalId;
    final withTables = role.tabs.contains(StaffTab.mesas) && branchId != null;
    final withPause = role.canManageAvailability && branchId != null;
    final withDeliveries = role == StaffRole.repartidor && branchId != null;
    final withDelayAlerts = receivesDelayAlerts(user);
    return MultiBlocProvider(
      providers: [
        if (role.usesOrders)
          BlocProvider(create: (_) => factories.createOrders(actor)..start()),
        if (withDeliveries)
          BlocProvider(create: (_) => factories.createDeliveries()..start()),
        BlocProvider(
          create: (_) => factories.createRestaurantStatus()..start(),
        ),
        if (role == StaffRole.superadmin)
          BlocProvider(create: (_) => factories.createRestaurants()..load()),
        if (withTables)
          BlocProvider(
            create: (_) => factories.createTables(branchId)..start(),
          ),
        if (withPause)
          BlocProvider(
            create: (_) => factories.createBranchPause(branchId)..start(),
          ),
      ],
      child: Builder(
        builder: (context) => StaffAutoRefresh(
          onPause: () {
            if (role.usesOrders) context.read<StaffOrdersViewModel>().pause();
            if (withDeliveries) context.read<DeliveriesViewModel>().pause();
            context.read<RestaurantStatusViewModel>().pause();
            if (withTables) context.read<TablesViewModel>().pause();
            if (withPause) context.read<BranchPauseViewModel>().pause();
          },
          onResume: () {
            if (role.usesOrders) context.read<StaffOrdersViewModel>().resume();
            if (withDeliveries) context.read<DeliveriesViewModel>().resume();
            context.read<RestaurantStatusViewModel>().resume();
            if (withTables) context.read<TablesViewModel>().resume();
            if (withPause) context.read<BranchPauseViewModel>().resume();
          },
          child: withDelayAlerts
              ? StaffPushListener(
                  push: factories.push,
                  registrar: factories.delayAlertsRegistrar,
                  // Un aviso con la app abierta: los pedidos se recargan.
                  onMessage: () => context.read<StaffOrdersViewModel>().load(),
                  child: StaffShell(navigationShell: shell, role: role),
                )
              : StaffShell(navigationShell: shell, role: role),
        ),
      ),
    );
  },
  branches: staffBranches(session: session, factories: factories),
);

/// Decide a dónde redirigir según la sesión y, con sesión, según el rol:
/// el cliente no entra a las rutas del personal y el personal solo entra a
/// las pestañas de su rol (RF-54). Devuelve `null` si no hay cambio.
String? redirectFor(
  SessionStatus status,
  String location, {
  SessionUser? user,
  bool updateRequired = false,
}) {
  // Versión menor que la mínima: solo la pantalla de actualizar (CA-51).
  // Se decide al salir del splash, cuando ya se leyó Remote Config.
  if (updateRequired && status != SessionStatus.unknown) {
    return location == AppRoutes.update ? null : AppRoutes.update;
  }
  if (location == AppRoutes.update) return AppRoutes.splash;
  switch (status) {
    case SessionStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SessionStatus.unauthenticated || SessionStatus.expired:
      final allowed =
          AppRoutes.public.contains(location) || AppRoutes.isOpen(location);
      return allowed ? null : AppRoutes.login;
    case SessionStatus.authenticated:
      final isEntry =
          location == AppRoutes.splash || AppRoutes.public.contains(location);
      final role = user == null
          ? null
          : StaffRole.of(user.rol, cargo: user.cargo);
      if (role == null) {
        if (isEntry || AppRoutes.isStaff(location)) return AppRoutes.locations;
        return null;
      }
      if (AppRoutes.isOpen(location)) return null;
      final tab = AppRoutes.staffTabOf(location);
      final allowed = tab != null && role.tabs.contains(tab);
      return allowed ? null : AppRoutes.staffTab(role.home);
  }
}

bool _never() => false;
