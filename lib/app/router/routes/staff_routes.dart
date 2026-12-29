import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/routes/route_helpers.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/views/deliveries_view.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/notifications_switch.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/admin_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/branch_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_form_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurants_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurant_detail_view.dart';
import 'package:sabor_politecnico/features/platform/presentation/views/restaurants_view.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/branch_pause_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/restaurant_status_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_products_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_products_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_profile_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/table_detail_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/tables_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/take_order_view.dart';

/// Fábricas de ViewModels para el shell y las rutas del personal (M9).
/// Se componen exclusivamente en `lib/app/di/injection.dart`.
class StaffRouteFactories {
  const StaffRouteFactories({
    required this.createOrders,
    required this.createDeliveries,
    required this.createTables,
    required this.createTakeOrder,
    required this.createRestaurantStatus,
    required this.createBranchPause,
    required this.createProducts,
    required this.createNewOrderSound,
    required this.push,
    required this.delayAlertsRegistrar,
    required this.createDelayAlertsSettings,
    required this.createRestaurants,
    required this.createRestaurantDetail,
    required this.createRestaurantForm,
    required this.createBranchForm,
    required this.createAdminForm,
    required this.createTileProvider,
    required this.locationProvider,
    required this.openUrl,
  });

  final StaffOrdersViewModel Function(StaffActor actor) createOrders;
  final DeliveriesViewModel Function() createDeliveries;
  final TablesViewModel Function(int sucursalId) createTables;
  final TakeOrderViewModel Function(int sucursalId, int tableId)
  createTakeOrder;
  final RestaurantStatusViewModel Function() createRestaurantStatus;

  /// Pausa de pedidos de la sucursal (RF-100).
  final BranchPauseViewModel Function(int sucursalId) createBranchPause;

  /// Productos de la sucursal con su interruptor (RF-99).
  final StaffProductsViewModel Function(int sucursalId) createProducts;

  /// Interruptor del sonido de pedidos nuevos (RF-101).
  final NewOrderSoundViewModel Function() createNewOrderSound;

  /// Recibe los avisos tocados y de primer plano (RF-102).
  final PushNotifications push;

  /// Registro del token FCM del personal que recibe avisos de demora.
  final PushRegistrar delayAlertsRegistrar;

  /// Interruptor «Avisos de pedidos demorados» de Perfil (RF-102).
  final NotificationsSettingsViewModel Function() createDelayAlertsSettings;
  final RestaurantsViewModel Function() createRestaurants;
  final RestaurantDetailViewModel Function(int id, VoidCallback onChanged)
  createRestaurantDetail;

  /// `editingId` solo al editar.
  final RestaurantFormViewModel Function(int? editingId) createRestaurantForm;
  final BranchFormViewModel Function(int restaurantId) createBranchForm;
  final AdminFormViewModel Function(int restaurantId) createAdminForm;
  final TileProvider Function() createTileProvider;
  final LocationProvider Function() locationProvider;

  /// Abre un enlace externo (atribución del mapa).
  final Future<bool> Function(Uri url) openUrl;
}

/// Ramas del shell del personal siguiendo el orden de [StaffTab].
List<StatefulShellBranch> staffBranches({
  required SessionCubit session,
  required StaffRouteFactories factories,
}) => [
  for (final tab in StaffTab.values)
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.staffTab(tab),
          builder: (context, state) => switch (tab) {
            StaffTab.pedidos => StaffBoardView(
              pauseControls: _managesAvailability(session),
            ),
            StaffTab.cocina => KitchenView(
              pauseControls: _managesAvailability(session),
            ),
            StaffTab.productos
                when !_managesAvailability(session) ||
                    session.user?.sucursalId == null =>
              NoBranchView(title: context.l10n.staffProductsTitle),
            StaffTab.productos => BlocProvider(
              create: (_) =>
                  factories.createProducts(session.user!.sucursalId!)..load(),
              child: const StaffProductsView(),
            ),
            StaffTab.listos => const ReadyView(),
            StaffTab.mesas when session.user?.sucursalId == null =>
              NoBranchView(title: context.l10n.staffTablesTitle),
            StaffTab.mesas => TablesView(
              onOpen: (table) => context.push(AppRoutes.staffTable(table.id)),
            ),
            StaffTab.perfil => _profile(context, session, factories),
            StaffTab.restaurantes => RestaurantsView(
              onOpen: (id) => context.push(AppRoutes.staffRestaurant(id)),
              onCreate: () => context.push(AppRoutes.staffRestaurantNew),
            ),
            StaffTab.entregas when session.user?.sucursalId == null =>
              NoBranchView(title: context.l10n.deliveriesTitle),
            StaffTab.entregas => DeliveriesView(openUrl: factories.openUrl),
          },
          routes: [
            if (tab == StaffTab.restaurantes) ...[
              GoRoute(
                path: 'nuevo',
                builder: (context, state) {
                  final list = context.read<RestaurantsViewModel>();
                  return BlocProvider(
                    create: (_) => factories.createRestaurantForm(null),
                    child: RestaurantFormView(
                      // Abre el detalle del restaurante recién creado.
                      onSaved: (restaurant) {
                        list.load();
                        context.pushReplacement(
                          AppRoutes.staffRestaurant(restaurant.id),
                        );
                      },
                    ),
                  );
                },
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');
                  if (id == null) return const NotFoundView();
                  final list = context.read<RestaurantsViewModel>();
                  return BlocProvider(
                    create: (_) =>
                        factories.createRestaurantDetail(id, list.load)..load(),
                    child: RestaurantDetailView(
                      onEdit: (restaurant) => context.push<bool>(
                        AppRoutes.staffRestaurantEdit(id),
                        extra: restaurant,
                      ),
                      onAddBranch: () => context.push<bool>(
                        AppRoutes.staffRestaurantBranchNew(id),
                      ),
                      onAddAdmin: () => context.push<bool>(
                        AppRoutes.staffRestaurantAdminNew(id),
                      ),
                    ),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'editar',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      final restaurant = state.extra;
                      if (id == null || restaurant is! Restaurant) {
                        return const NotFoundView();
                      }
                      return BlocProvider(
                        create: (_) => factories.createRestaurantForm(id),
                        child: RestaurantFormView(
                          initial: restaurant,
                          onSaved: (_) => context.pop(true),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'sucursal',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      if (id == null) return const NotFoundView();
                      return BlocProvider(
                        create: (_) => factories.createBranchForm(id),
                        child: BranchFormView(
                          locationProvider: factories.locationProvider(),
                          tileProvider: factories.createTileProvider(),
                          openUrl: factories.openUrl,
                          onSaved: (_) => context.pop(true),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'administrador',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      if (id == null) return const NotFoundView();
                      return BlocProvider(
                        create: (_) => factories.createAdminForm(id),
                        child: AdminFormView(onSaved: (_) => context.pop(true)),
                      );
                    },
                  ),
                ],
              ),
            ],
            if (tab == StaffTab.mesas)
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');
                  if (id == null || session.user?.sucursalId == null) {
                    return const NotFoundView();
                  }
                  return TableDetailView(
                    tableId: id,
                    tableName: _tableName(context, id),
                    onNewRound: () =>
                        context.push(AppRoutes.staffTableRound(id)),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'ronda',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      final branchId = session.user?.sucursalId;
                      if (branchId == null) return const NotFoundView();
                      return BlocProvider(
                        create: (_) =>
                            factories.createTakeOrder(branchId, id)..load(),
                        child: TakeOrderView(
                          tableName: _tableName(context, id),
                          onPlaced: () {
                            context.read<StaffOrdersViewModel>().load();
                            context.read<TablesViewModel>().load();
                            context.pop();
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
          ],
        ),
      ],
    ),
];

StaffRole? _roleOf(SessionCubit session) {
  final user = session.user;
  return StaffRole.of(user?.rol, cargo: user?.cargo);
}

/// El rol de la sesión marca productos y pausa pedidos (RF-99, RF-100) y
/// tiene sucursal.
bool _managesAvailability(SessionCubit session) =>
    (_roleOf(session)?.canManageAvailability ?? false) &&
    session.user?.sucursalId != null;

/// Perfil del personal con los interruptores que su rol tiene: sonido de
/// pedidos nuevos (RF-101) y avisos de pedidos demorados (RF-102).
Widget _profile(
  BuildContext context,
  SessionCubit session,
  StaffRouteFactories factories,
) {
  final role = _roleOf(session);
  final withSound = _hearsNewOrders(session);
  final withDelayAlerts = receivesDelayAlerts(session.user);
  final clearsDeliveries =
      role == StaffRole.repartidor && session.user?.sucursalId != null;
  final profile = StaffProfileView(
    showSoundSwitch: withSound,
    delayAlertsTile: withDelayAlerts
        ? BlocProvider(
            create: (_) => factories.createDelayAlertsSettings()..load(),
            child: NotificationsSwitch(
              key: const Key('delay_alerts_switch'),
              copy: NotificationsSwitchCopy(
                title: context.l10n.staffDelayAlertsTitle,
                subtitle: context.l10n.staffDelayAlertsSubtitle,
              ),
            ),
          )
        : null,
    // Con el JWT aún válido: el servidor deja de avisar a este teléfono, o el
    // repartidor limpia de memoria direcciones y teléfonos (RN-93).
    beforeLogout: withDelayAlerts
        ? factories.delayAlertsRegistrar.signOut
        : clearsDeliveries
        ? () async => context.read<DeliveriesViewModel>().clear()
        : null,
  );
  if (!withSound) return profile;
  return BlocProvider(
    create: (_) => factories.createNewOrderSound()..load(),
    child: profile,
  );
}

/// Quién recibe el aviso de pedidos demorados (RF-102): admin de sucursal,
/// cajero y empleado, y solo si tienen sucursal.
bool receivesDelayAlerts(SessionUser? user) =>
    (StaffRole.of(user?.rol, cargo: user?.cargo)?.receivesDelayAlerts ??
        false) &&
    user?.sucursalId != null;

/// El rol de la sesión oye el aviso de pedidos nuevos (RF-101).
bool _hearsNewOrders(SessionCubit session) =>
    _roleOf(session)?.hearsNewOrders ?? false;

/// Nombre de la mesa según la lista cargada ("Mesa N" si aún no está).
String _tableName(BuildContext context, int id) {
  final tables = context.read<TablesViewModel>().state.tables;
  return tables.where((t) => t.id == id).firstOrNull?.nombre ??
      context.l10n.staffTableFallbackName(id);
}
