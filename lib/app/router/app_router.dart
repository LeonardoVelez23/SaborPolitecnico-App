import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/linked_providers_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/complete_social_registration_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/link_social_account_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/linked_providers_tile.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_offer_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_offer_listener.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_reset_tile.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/stream_listenable.dart';
import 'package:sabor_politecnico/app/shell/catalog_auto_refresh.dart';
import 'package:sabor_politecnico/app/shell/main_shell.dart';
import 'package:sabor_politecnico/app/shell/staff_shell.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/staff_orders_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/tables_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/take_order_viewmodel.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_profile_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/staff_queue_views.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/table_detail_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/tables_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/views/take_order_view.dart';
import 'package:sabor_politecnico/features/staff/presentation/widgets/staff_auto_refresh.dart';
import 'package:sabor_politecnico/app/splash/splash_view.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/recover_password_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/register_view.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/locations_view.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/branch_title.dart';
import 'package:sabor_politecnico/features/cart/domain/entities/cart_product.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:sabor_politecnico/features/cart/presentation/viewmodels/cart_viewmodel.dart';
import 'package:sabor_politecnico/features/cart/presentation/views/cart_view.dart';
import 'package:sabor_politecnico/features/cart/presentation/widgets/add_to_cart_button.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';
import 'package:sabor_politecnico/features/legal/presentation/views/legal_view.dart';
import 'package:sabor_politecnico/features/menu/domain/entities/product.dart';
import 'package:sabor_politecnico/features/menu/presentation/viewmodels/menu_viewmodel.dart';
import 'package:sabor_politecnico/features/menu/presentation/views/menu_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/order_detail_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/orders_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/orders_auto_refresh.dart';
import 'package:sabor_politecnico/features/orders/presentation/widgets/payment_page.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/payments_viewmodel.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payment_result_view.dart';
import 'package:sabor_politecnico/features/orders/presentation/views/payments_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/privacy_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/change_password_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_state.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/change_password_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/edit_profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/features/app_update/presentation/viewmodels/update_notice_viewmodel.dart';
import 'package:sabor_politecnico/features/app_update/presentation/views/update_required_view.dart';
import 'package:sabor_politecnico/features/app_update/presentation/widgets/remote_notices.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/crash_reports_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/widgets/crash_reports_switch.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/notifications_switch.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/push_notifications_listener.dart';

/// [updateRequired] dice si la versión instalada es menor que la mínima de
/// Remote Config (RF-52); se consulta en cada redirección.
GoRouter createRouter(
  SessionCubit session, {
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
    GoRoute(
      path: AppRoutes.update,
      pageBuilder: (context, state) =>
          _fadePage(state, const UpdateRequiredView()),
    ),
    GoRoute(
      path: AppRoutes.splash,
      pageBuilder: (context, state) => _fadePage(state, const SplashView()),
    ),
    GoRoute(
      path: AppRoutes.login,
      // Fundido: el símbolo vuela del splash al login (Hero) sin que la
      // pantalla se deslice.
      pageBuilder: (context, state) => _fadePage(
        state,
        BlocProvider(
          create: (_) => sl<LoginViewModel>()..loadBiometric(),
          child: LoginView(
            sessionExpired: session.state == SessionStatus.expired,
            social: _socialSection(),
          ),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<RegisterViewModel>()..loadLegalVersion(),
        child: RegisterView(social: _socialSection(dividerBelow: true)),
      ),
    ),
    GoRoute(
      path: AppRoutes.completeRegistration,
      redirect: (context, state) =>
          state.extra is SocialProfile ? null : AppRoutes.login,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            sl<CompleteSocialRegistrationViewModel>()..loadLegalVersion(),
        child: CompleteSocialRegistrationView(
          profile: state.extra! as SocialProfile,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.linkAccount,
      redirect: (context, state) =>
          state.extra is String ? null : AppRoutes.login,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<LinkSocialAccountViewModel>(),
        child: LinkSocialAccountView(email: state.extra! as String),
      ),
    ),
    GoRoute(
      path: AppRoutes.recoverPassword,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<RecoverPasswordViewModel>(),
        child: const RecoverPasswordView(),
      ),
    ),
    GoRoute(
      path: AppRoutes.legal,
      builder: (context, state) {
        final type = LegalDocumentType.tryParse(state.pathParameters['tipo']);
        if (type == null) return const _NotFoundView();
        return BlocProvider(
          create: (_) => sl<LegalViewModel>(param1: type)..load(),
          child: const LegalView(),
        );
      },
    ),
    _staffShell(session),
    StatefulShellRoute.indexedStack(
      // Carrito y Mis pedidos viven mientras dura la sesión (al cerrarla se
      // descartan). El carrito se recupera del servidor. Al enviar un
      // pedido, Mis pedidos se recarga.
      builder: (context, state, shell) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<BranchViewModel>()..load()),
          BlocProvider(create: (_) => sl<MenuViewModel>()),
          BlocProvider(create: (_) => sl<CartViewModel>()..load()),
          BlocProvider(create: (_) => sl<OrdersViewModel>()..load()),
          BlocProvider(create: (_) => sl<ProfileViewModel>()..load()),
          // Las pantallas del cliente se crean en cada inicio de sesión:
          // ahí se ofrece activar la huella (RF-35).
          BlocProvider(create: (_) => sl<BiometricOfferViewModel>()..check()),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<CartViewModel, CartState>(
              listenWhen: (a, b) =>
                  b.status == CartStatus.placed &&
                  a.placedOrder != b.placedOrder,
              listener: (context, _) => context.read<OrdersViewModel>().load(),
            ),
            // Tras el primer pedido se ofrecen los avisos (una sola vez):
            // así no se encima con la ubicación ni con la huella del login.
            BlocListener<CartViewModel, CartState>(
              listenWhen: (a, b) =>
                  b.status == CartStatus.placed &&
                  a.placedOrder != b.placedOrder,
              listener: (context, _) => unawaited(
                maybeAskForPushPermission(context, sl<PushNotifications>()),
              ),
            ),
            // Un carrito guardado (quizá desde otro teléfono) manda: el
            // menú muestra la sucursal de sus productos (RF-39).
            BlocListener<CartViewModel, CartState>(
              listenWhen: (a, b) => a.cart.sucursalId != b.cart.sucursalId,
              listener: (context, _) => _followCart(context),
            ),
            BlocListener<BranchViewModel, BranchState>(
              listenWhen: (a, b) => a.status != b.status,
              listener: (context, _) => _followCart(context),
            ),
            // Topic FCM `sucursal_<id>` y clave técnica para reportes de fallos.
            BlocListener<BranchViewModel, BranchState>(
              listenWhen: (a, b) => a.selected?.id != b.selected?.id,
              listener: (context, state) {
                if (state.selected case final branch?) {
                  unawaited(sl<CatalogSync>().selectBranch(branch.id));
                  unawaited(
                    sl<CrashReporter>().setKey(CrashKeys.branch, branch.id),
                  );
                }
              },
            ),
          ],
          child: BiometricOfferListener(
            // Primero se responde el permiso de ubicación (lo pide la
            // carga de sucursales); después, la huella.
            waitFor: _beforeBiometricOffer,
            child: OrdersAutoRefresh(
              child: Builder(
                builder: (context) => PaymentReturnListener(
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
                    push: sl<PushNotifications>(),
                    // Un aviso con la app abierta: Mis pedidos se recarga
                    // (también el detalle que esté a la vista).
                    onMessage: () => context.read<OrdersViewModel>().load(),
                    child: CatalogAutoRefresh(
                      catalogSync: sl<CatalogSync>(),
                      currentBranchId: () =>
                          context.read<BranchViewModel>().state.selected?.id,
                      onCatalogPush: () {
                        unawaited(
                          context.read<MenuViewModel>().reloadSilently(
                            force: true,
                          ),
                        );
                        unawaited(
                          context.read<BranchViewModel>().load(silent: true),
                        );
                      },
                      onResume: () {
                        unawaited(
                          context.read<BranchViewModel>().load(silent: true),
                        );
                        unawaited(
                          context.read<MenuViewModel>().reloadSilently(),
                        );
                      },
                      child: MainShell(navigationShell: shell),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.locations,
              builder: (context, state) => LocationsView(
                tileProvider: sl<TileProvider>(),
                onChoose: (branch) async {
                  if (await _chooseBranch(context, branch) && context.mounted) {
                    context.go(AppRoutes.menu);
                  }
                },
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.menu,
              builder: (context, state) => const _BranchMenu(),
              routes: [
                GoRoute(
                  path: 'sucursales',
                  builder: (context, state) => BranchesView(
                    onSelected: (branch) async {
                      if (await _chooseBranch(context, branch) &&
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
              builder: (context, state) => CartView(
                cardPaymentEnabled: _settings.cardPaymentEnabled,
                branchNameOf: (id) {
                  final branch = context
                      .read<BranchViewModel>()
                      .state
                      .branches
                      .where((b) => b.id == id)
                      .firstOrNull;
                  return branch == null
                      ? null
                      : '${branch.restauranteNombre} · ${branch.nombre}';
                },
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
                    if (id == null) return const _NotFoundView();
                    return OrderDetailView(
                      orderId: id,
                      cardPaymentEnabled: _settings.cardPaymentEnabled,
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
                  create: (_) => sl<LinkedProvidersViewModel>()..load(),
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
                  create: (_) => sl<BiometricSettingsViewModel>()..load(),
                  child: const BiometricResetTile(),
                ),
                notificationsTile: BlocProvider(
                  create: (_) => sl<NotificationsSettingsViewModel>()..load(),
                  child: const NotificationsSwitch(),
                ),
                // Con el JWT aún válido: el servidor deja de avisar a este
                // teléfono (RF-47).
                beforeLogout: sl<PushNotifications>().signOut,
              ),
              routes: [
                GoRoute(
                  path: 'editar',
                  builder: (context, state) => const EditProfileView(),
                ),
                GoRoute(
                  path: 'contrasenia',
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<ChangePasswordViewModel>(),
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
                  path: 'pagos',
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<PaymentsViewModel>()..load(),
                    child: const PaymentsView(),
                  ),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) {
                        final id = int.tryParse(
                          state.pathParameters['id'] ?? '',
                        );
                        if (id == null) return const _NotFoundView();
                        return OrderDetailView(
                          orderId: id,
                          cardPaymentEnabled: _settings.cardPaymentEnabled,
                        );
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'privacidad',
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<PrivacyViewModel>()..load(),
                    child: PrivacyView(
                      crashReports: BlocProvider(
                        create: (_) => sl<CrashReportsViewModel>()..load(),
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
      ],
    ),
  ],
);

/// Menú de la sucursal elegida; sin sucursal, la lista para elegirla.
class _BranchMenu extends StatefulWidget {
  const _BranchMenu();

  @override
  State<_BranchMenu> createState() => _BranchMenuState();
}

class _BranchMenuState extends State<_BranchMenu> {
  @override
  void initState() {
    super.initState();
    final branch = context.read<BranchViewModel>().state.selected;
    if (branch != null) {
      unawaited(context.read<MenuViewModel>().showBranch(branch.id));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<BranchViewModel, BranchState>(
        listenWhen: (a, b) => a.selected?.id != b.selected?.id,
        listener: (context, state) {
          if (state.selected case final branch?) {
            unawaited(context.read<MenuViewModel>().showBranch(branch.id));
          }
        },
        builder: (context, state) {
          final branch = state.selected;
          if (branch == null) {
            return switch (state.status) {
              BranchStatus.loading => const Scaffold(body: LoadingView()),
              _ => BranchesView(
                onSelected: (branch) => _chooseBranch(context, branch),
              ),
            };
          }
          final offline = context.select<MenuViewModel, bool>(
            (vm) => vm.state.fromOfflineCache,
          );
          return MenuView(
            title: BranchTitle(
              branch: branch,
              onTap: () => context.push(AppRoutes.branches),
            ),
            notice: !branch.abierta
                ? context.l10n.branchClosedNotice
                : offline
                ? context.l10n.menuOfflineNotice
                : null,
            header: BlocProvider(
              create: (_) => sl<UpdateNoticeViewModel>()..load(),
              child: RemoteNotices(notice: _settings.notice),
            ),
            productAction: (product) => AddToCartButton(
              product: _toCartProduct(product),
              closed: !branch.abierta,
              offline: offline,
            ),
          );
        },
      );
}

/// Elige [branch]. Si el carrito tiene productos de otra sucursal, pide
/// confirmar y lo vacía (un pedido es de una sola sucursal, RF-39).
/// Devuelve si se cambió.
Future<bool> _chooseBranch(BuildContext context, Branch branch) async {
  final cart = context.read<CartViewModel>();
  final branches = context.read<BranchViewModel>();
  final cartBranch = cart.state.cart.sucursalId;
  if (cartBranch != null && cartBranch != branch.id) {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.branchSwitchTitle),
        content: Text(l10n.branchSwitchMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.branchSwitchConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    cart.clear();
  }
  await branches.select(branch);
  return true;
}

/// El menú muestra la sucursal del carrito, si tiene productos.
void _followCart(BuildContext context) {
  final cartBranch = context.read<CartViewModel>().state.cart.sucursalId;
  final branches = context.read<BranchViewModel>();
  if (cartBranch != null && branches.state.status == BranchStatus.ready) {
    branches.selectById(cartBranch);
  }
}

/// Espera a que terminen de cargar las sucursales (y la ubicación).
Future<void> _branchesLoaded(BuildContext context) async {
  final branches = context.read<BranchViewModel>();
  if (branches.state.status != BranchStatus.loading) return;
  await branches.stream
      .firstWhere((s) => s.status != BranchStatus.loading)
      .timeout(const Duration(seconds: 20), onTimeout: () => branches.state);
}

/// Antes de ofrecer la huella: espera a que carguen las sucursales y se
/// responda el permiso de ubicación para no encimar dos diálogos (UX-26).
Future<void> _beforeBiometricOffer(BuildContext context) async {
  await _branchesLoaded(context);
  await Future<void>.delayed(Duration.zero);
}

/// Une el menú con el carrito: copia del producto con lo que el carrito usa.
CartProduct _toCartProduct(Product product) => CartProduct(
  id: product.id,
  nombre: product.nombre,
  precio: product.precio,
  stock: product.stock,
  imagenCodigo: product.imagenCodigo,
  sucursalId: product.sucursalId,
);

/// Pantallas del personal (M9). Las ramas siguen el orden de [StaffTab];
/// el redirect impide entrar a las que el rol no tiene.
StatefulShellRoute _staffShell(
  SessionCubit session,
) => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) {
    final user = session.user;
    final role = StaffRole.fromApi(user?.rol);
    // El redirect ya sacó a quien no es personal.
    if (user == null || role == null) return const SizedBox.shrink();
    final actor = StaffActor(
      id: user.id,
      role: role,
      sucursalId: user.sucursalId,
    );
    final branchId = user.sucursalId;
    final withTables = role.tabs.contains(StaffTab.mesas) && branchId != null;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<StaffOrdersViewModel>(param1: actor)..start(),
        ),
        if (withTables)
          BlocProvider(
            create: (_) => sl<TablesViewModel>(param1: branchId)..start(),
          ),
      ],
      child: Builder(
        builder: (context) => StaffAutoRefresh(
          onPause: () {
            context.read<StaffOrdersViewModel>().pause();
            if (withTables) context.read<TablesViewModel>().pause();
          },
          onResume: () {
            context.read<StaffOrdersViewModel>().resume();
            if (withTables) context.read<TablesViewModel>().resume();
          },
          child: StaffShell(navigationShell: shell, role: role),
        ),
      ),
    );
  },
  branches: [
    for (final tab in StaffTab.values)
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.staffTab(tab),
            builder: (context, state) => switch (tab) {
              StaffTab.pedidos => const StaffBoardView(),
              StaffTab.cocina => const KitchenView(),
              StaffTab.listos => const ReadyView(),
              StaffTab.mesas when session.user?.sucursalId == null =>
                NoBranchView(title: context.l10n.staffTablesTitle),
              StaffTab.mesas => TablesView(
                onOpen: (table) => context.push(AppRoutes.staffTable(table.id)),
              ),
              StaffTab.perfil => const StaffProfileView(),
            },
            routes: [
              if (tab == StaffTab.mesas)
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    if (id == null || session.user?.sucursalId == null) {
                      return const _NotFoundView();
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
                        if (branchId == null) return const _NotFoundView();
                        return BlocProvider(
                          create: (_) => sl<TakeOrderViewModel>(
                            param1: branchId,
                            param2: id,
                          )..load(),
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
  ],
);

/// Nombre de la mesa según la lista cargada ("Mesa N" si aún no está).
String _tableName(BuildContext context, int id) {
  final tables = context.read<TablesViewModel>().state.tables;
  return tables.where((t) => t.id == id).firstOrNull?.nombre ??
      context.l10n.staffTableFallbackName(id);
}

/// Página que entra y sale con un fundido (arranque y login). Con "reducir
/// movimiento" cambia sin animación.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            ),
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
      final role = user == null ? null : StaffRole.fromApi(user.rol);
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

/// Configuración remota activa (Remote Config, RF-53).
RemoteSettings get _settings => sl<AppConfig>().settings;

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) =>
      MessageView(icon: Icons.help_outline, title: context.l10n.pageNotFound);
}

/// "Continuar con Google" del login y del registro (RF-49). Sin proveedores
/// (p. ej. en los tests) no se dibuja nada.
Widget? _socialSection({bool dividerBelow = false}) {
  if (sl<SocialSignIn>().providers.isEmpty) return null;
  return BlocProvider(
    create: (_) => sl<SocialLoginViewModel>(),
    child: SocialSignInSection(dividerBelow: dividerBelow),
  );
}
