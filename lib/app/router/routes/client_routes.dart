import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/coordinators/client_coordinator.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/routes/route_helpers.dart';
import 'package:sabor_politecnico/app/shell/branch_menu_view.dart';
import 'package:sabor_politecnico/app/shell/favorite_actions.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';
import 'package:sabor_politecnico/core/domain/delivery_address.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/core/location/location_provider.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/address_form_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_state.dart';
import 'package:sabor_politecnico/features/addresses/presentation/viewmodels/addresses_viewmodel.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/address_form_view.dart';
import 'package:sabor_politecnico/features/addresses/presentation/views/addresses_view.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/linked_providers_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_reset_tile.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/linked_providers_tile.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_switch_dialog.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/delivery_quote_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/notifications_switch.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/order_rating_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/orders/domain/entities/order.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payment_result_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payments_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/crash_reports_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/change_password_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/edit_profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/crash_reports_switch.dart';

/// Fábricas de ViewModels y dependencias para el shell y las rutas del cliente.
/// Se componen exclusivamente en `lib/app/di/injection.dart`.
class ClientRouteFactories {
  const ClientRouteFactories({
    required this.createBranch,
    required this.createLocations,
    required this.createMenu,
    required this.createCart,
    required this.createDeliveryQuote,
    required this.createAddresses,
    required this.createAddressForm,
    required this.locationProvider,
    required this.createFavorites,
    required this.createOrders,
    required this.createOrderRating,
    required this.createProfile,
    required this.createBiometricOffer,
    required this.createTileProvider,
    required this.createLinkedProviders,
    required this.createBiometricSettings,
    required this.createNotificationsSettings,
    required this.createChangePassword,
    required this.createPayments,
    required this.createPrivacy,
    required this.createCrashReports,
    required this.createUpdateNotice,
    required this.settings,
    required this.coordinator,
    required this.urlLauncher,
  });

  final BranchViewModel Function() createBranch;
  final LocationsViewModel Function() createLocations;
  final MenuViewModel Function() createMenu;
  final CartViewModel Function() createCart;
  final DeliveryQuoteViewModel Function() createDeliveryQuote;
  final AddressesViewModel Function() createAddresses;
  final AddressFormViewModel Function(int? editingId) createAddressForm;
  final LocationProvider Function() locationProvider;
  final FavoritesViewModel Function() createFavorites;
  final OrdersViewModel Function() createOrders;
  final OrderRatingViewModel Function(int orderId) createOrderRating;
  final ProfileViewModel Function() createProfile;
  final BiometricOfferViewModel Function() createBiometricOffer;
  final TileProvider Function() createTileProvider;
  final LinkedProvidersViewModel Function() createLinkedProviders;
  final BiometricSettingsViewModel Function() createBiometricSettings;
  final NotificationsSettingsViewModel Function() createNotificationsSettings;
  final ChangePasswordViewModel Function() createChangePassword;
  final PaymentsViewModel Function() createPayments;
  final PrivacyViewModel Function() createPrivacy;
  final CrashReportsViewModel Function() createCrashReports;
  final UpdateNoticeViewModel Function() createUpdateNotice;
  final RemoteSettings Function() settings;
  final ClientCoordinator coordinator;
  final UrlLauncher urlLauncher;
}

/// Ramas del shell del cliente: Locales, Menú, Carrito, Pedidos y Perfil.
List<StatefulShellBranch> clientBranches(ClientRouteFactories factories) => [
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.locations,
        builder: (context, state) {
          final tileProvider = factories.createTileProvider();
          return BlocProvider(
            create: (_) => factories.createLocations(),
            child: Builder(
              builder: (context) {
                final favoriteBranchIds = context
                    .select<FavoritesViewModel, Set<int>>(
                      (vm) => vm.state.branchIds,
                    );
                return LocationsView(
                  favoriteBranchIds: favoriteBranchIds,
                  favoriteAction: (branch, {floating = false}) =>
                      BranchFavoriteButton(
                        key: Key(
                          floating
                              ? 'location_floating_favorite_${branch.id}'
                              : 'location_favorite_${branch.id}',
                        ),
                        branchId: branch.id,
                      ),
                  tileProvider: tileProvider,
                  launchUri: factories.urlLauncher.openExternal,
                  onChoose: (branch) async {
                    if (await _chooseBranch(
                          context,
                          branch,
                          factories.coordinator,
                        ) &&
                        context.mounted) {
                      context.go(AppRoutes.menu);
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.menu,
        builder: (context, state) => BranchMenuView(
          onChooseBranch: (ctx, branch) =>
              _chooseBranch(ctx, branch, factories.coordinator),
          onOpenBranches: () => context.push(AppRoutes.branches),
          createUpdateNotice: factories.createUpdateNotice,
          notice: () => factories.settings().notice,
          openStore: factories.urlLauncher.openExternal,
        ),
        routes: [
          GoRoute(
            path: 'sucursales',
            builder: (context, state) => BranchesView(
              onSelected: (branch) async {
                if (await _chooseBranch(
                      context,
                      branch,
                      factories.coordinator,
                    ) &&
                    context.mounted) {
                  context.pop();
                }
              },
            ),
          ),
        ],
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => BlocBuilder<BranchViewModel, BranchState>(
          builder: (context, _) =>
              BlocBuilder<AddressesViewModel, AddressesState>(
                builder: (context, addressesState) => CartView(
                  cardPaymentEnabled: factories.settings().cardPaymentEnabled,
                  branchNameOf: (id) => factories.coordinator.branchDisplayName(
                    context.read<BranchViewModel>(),
                    id,
                  ),
                  pickupInfoOf: (id) => factories.coordinator.pickupInfo(
                    context.read<BranchViewModel>(),
                    id,
                  ),
                  addresses: addressesState.addresses,
                  addressesLoading:
                      addressesState.status == AddressesStatus.loading,
                  addressesError: addressesState.error,
                  onReloadAddresses: context.read<AddressesViewModel>().load,
                  canAddAddress: addressesState.canAdd,
                  onAddAddress: () =>
                      context.push<DeliveryAddress>(AppRoutes.addressNew),
                ),
              ),
        ),
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrdersView(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) return const NotFoundView();
              return OrderDetailView(
                orderId: id,
                cardPaymentEnabled: factories.settings().cardPaymentEnabled,
                openPage: factories.urlLauncher.openInAppBrowser,
                reviewUriOf: (branchId) => factories.coordinator.reviewWriteUri(
                  context.read<BranchViewModel>(),
                  branchId,
                ),
                openLink: factories.urlLauncher.openExternal,
                createRatingViewModel: factories.createOrderRating,
                onReorder: _reorderOf(context, factories.coordinator),
              );
            },
            routes: [
              GoRoute(
                path: 'pago',
                builder: (context, state) => PaymentResultView(
                  orderId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => ProfileView(
          // Perfil no conoce el feature auth: el router une ambos.
          linkedProvidersTile: BlocProvider(
            create: (_) => factories.createLinkedProviders()..load(),
            // Al crear una contraseña ya se puede desvincular Google.
            child: BlocListener<ProfileViewModel, ProfileState>(
              listenWhen: (a, b) =>
                  a.profile != null &&
                  a.profile?.hasPassword != b.profile?.hasPassword,
              listener: (context, _) =>
                  context.read<LinkedProvidersViewModel>().load(),
              child: const LinkedProvidersTile(),
            ),
          ),
          biometricTile: BlocProvider(
            create: (_) => factories.createBiometricSettings()..load(),
            child: const BiometricResetTile(),
          ),
          notificationsTile: BlocProvider(
            create: (_) => factories.createNotificationsSettings()..load(),
            child: const NotificationsSwitch(),
          ),
          // Con el JWT aún válido: el servidor deja de avisar a este
          // teléfono (RF-47).
          beforeLogout: factories.coordinator.signOutPush,
        ),
        routes: [
          GoRoute(
            path: 'editar',
            builder: (context, state) => const EditProfileView(),
          ),
          GoRoute(
            path: 'contrasenia',
            builder: (context, state) => BlocProvider(
              create: (_) => factories.createChangePassword(),
              // Reactivo al perfil: si aún no cargó, la vista ofrece
              // reintentar y se actualiza cuando llega el correo.
              child: BlocBuilder<ProfileViewModel, ProfileState>(
                buildWhen: (a, b) =>
                    a.profile?.correo != b.profile?.correo ||
                    a.profile?.hasPassword != b.profile?.hasPassword,
                builder: (context, profile) => ChangePasswordView(
                  correo: profile.profile?.correo ?? '',
                  onReloadEmail: context.read<ProfileViewModel>().load,
                  hasPassword: profile.profile?.hasPassword ?? true,
                  // Una cuenta de Google ya tiene contraseña propia.
                  onDone: context.read<ProfileViewModel>().load,
                ),
              ),
            ),
          ),
          GoRoute(
            path: 'direcciones',
            builder: (context, state) => AddressesView(
              onAdd: () => context.push<DeliveryAddress>(AppRoutes.addressNew),
              onEdit: (address) => context.push<DeliveryAddress>(
                AppRoutes.addressEdit(address.id),
                extra: address,
              ),
            ),
            routes: [
              GoRoute(
                path: 'nueva',
                builder: (context, state) => BlocProvider(
                  create: (_) => factories.createAddressForm(null),
                  child: AddressFormView(
                    locationProvider: factories.locationProvider(),
                    tileProvider: factories.createTileProvider(),
                    openUrl: factories.urlLauncher.openExternal,
                    onSaved: (address) {
                      context.read<AddressesViewModel>().upsert(address);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showAppSnackBar(
                          content: Text(context.l10n.addressesSaved),
                        );
                      context.pop(address);
                    },
                  ),
                ),
              ),
              GoRoute(
                path: ':id/editar',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');
                  if (id == null) return const NotFoundView();
                  final extra = state.extra;
                  final initial = extra is DeliveryAddress
                      ? extra
                      : context.read<AddressesViewModel>().state.byId(id);
                  if (initial == null) return const NotFoundView();
                  return BlocProvider(
                    create: (_) => factories.createAddressForm(id),
                    child: AddressFormView(
                      initial: initial,
                      locationProvider: factories.locationProvider(),
                      tileProvider: factories.createTileProvider(),
                      openUrl: factories.urlLauncher.openExternal,
                      onSaved: (address) {
                        context.read<AddressesViewModel>().upsert(address);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showAppSnackBar(
                            content: Text(context.l10n.addressesSaved),
                          );
                        context.pop(address);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: 'pagos',
            builder: (context, state) => BlocProvider(
              create: (_) => factories.createPayments()..load(),
              child: const PaymentsView(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id'] ?? '');
                  if (id == null) return const NotFoundView();
                  return OrderDetailView(
                    orderId: id,
                    cardPaymentEnabled: factories.settings().cardPaymentEnabled,
                    openPage: factories.urlLauncher.openInAppBrowser,
                    reviewUriOf: (branchId) =>
                        factories.coordinator.reviewWriteUri(
                          context.read<BranchViewModel>(),
                          branchId,
                        ),
                    openLink: factories.urlLauncher.openExternal,
                    createRatingViewModel: factories.createOrderRating,
                    onReorder: _reorderOf(context, factories.coordinator),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: 'privacidad',
            builder: (context, state) => BlocProvider(
              create: (_) => factories.createPrivacy()..load(),
              child: PrivacyView(
                crashReports: BlocProvider(
                  create: (_) => factories.createCrashReports()..load(),
                  child: const CrashReportsSwitch(),
                ),
                hasPassword:
                    context
                        .read<ProfileViewModel>()
                        .state
                        .profile
                        ?.hasPassword ??
                    true,
              ),
            ),
          ),
        ],
      ),
    ],
  ),
];

/// «Pedir de nuevo» del detalle de un pedido (une orders, menu y cart).
Future<Result<bool>> Function(Order order) _reorderOf(
  BuildContext context,
  ClientCoordinator coordinator,
) =>
    (order) => coordinator.reorder(
      order: order,
      branches: context.read<BranchViewModel>(),
      cart: context.read<CartViewModel>(),
      confirmClearCart: () => showBranchSwitchDialog(context),
    );

Future<bool> _chooseBranch(
  BuildContext context,
  Branch branch,
  ClientCoordinator coordinator,
) => coordinator.chooseBranch(
  branch: branch,
  branches: context.read<BranchViewModel>(),
  cart: context.read<CartViewModel>(),
  confirmClearCart: () => showBranchSwitchDialog(context),
);
