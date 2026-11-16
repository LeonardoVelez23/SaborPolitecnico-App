import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/biometric_settings_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/biometric_setting_tile.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/stream_listenable.dart';
import 'package:sabor_politecnico/app/shell/main_shell.dart';
import 'package:sabor_politecnico/app/splash/splash_view.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/recover_password_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/register_view.dart';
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
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/change_password_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/edit_profile_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/privacy_view.dart';
import 'package:sabor_politecnico/features/profile/presentation/views/profile_view.dart';
import 'package:sabor_politecnico/shared/widgets/status_views.dart';

GoRouter createRouter(SessionCubit session) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: StreamListenable(session.stream),
  redirect: (context, state) =>
      redirectFor(session.state, state.matchedLocation),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashView(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<LoginViewModel>()..loadBiometric(),
        child: LoginView(
          sessionExpired: session.state == SessionStatus.expired,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => BlocProvider(
        create: (_) => sl<RegisterViewModel>()..loadLegalVersion(),
        child: const RegisterView(),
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
    StatefulShellRoute.indexedStack(
      // Carrito y Mis pedidos viven mientras dura la sesión (al cerrarla se
      // descartan). El carrito se recupera del servidor. Al enviar un
      // pedido, Mis pedidos se recarga.
      builder: (context, state, shell) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<CartViewModel>()..load()),
          BlocProvider(create: (_) => sl<OrdersViewModel>()..load()),
          BlocProvider(create: (_) => sl<ProfileViewModel>()..load()),
        ],
        child: BlocListener<CartViewModel, CartState>(
          listenWhen: (a, b) =>
              b.status == CartStatus.placed && a.placedOrder != b.placedOrder,
          listener: (context, _) => context.read<OrdersViewModel>().load(),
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
                child: MainShell(navigationShell: shell),
              ),
            ),
          ),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.menu,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<MenuViewModel>()..load(),
                child: MenuView(
                  productAction: (product) =>
                      AddToCartButton(product: _toCartProduct(product)),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.cart,
              builder: (context, state) => const CartView(),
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
                    return OrderDetailView(orderId: id);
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
                biometricTile: BlocProvider(
                  create: (_) => sl<BiometricSettingsViewModel>()..load(),
                  child: const BiometricSettingTile(),
                ),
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
                    child: ChangePasswordView(
                      correo:
                          context
                              .read<ProfileViewModel>()
                              .state
                              .profile
                              ?.correo ??
                          '',
                    ),
                  ),
                ),
                GoRoute(
                  path: 'pagos',
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<PaymentsViewModel>()..load(),
                    child: const PaymentsView(),
                  ),
                ),
                GoRoute(
                  path: 'privacidad',
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<PrivacyViewModel>()..load(),
                    child: const PrivacyView(),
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

/// Une el menú con el carrito: copia del producto con lo que el carrito usa.
CartProduct _toCartProduct(Product product) => CartProduct(
  id: product.id,
  nombre: product.nombre,
  precio: product.precio,
  stock: product.stock,
  imagenCodigo: product.imagenCodigo,
);

/// Decide a dónde redirigir según la sesión. Devuelve `null` si no hay cambio.
String? redirectFor(SessionStatus status, String location) {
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
      return isEntry ? AppRoutes.menu : null;
  }
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) =>
      MessageView(icon: Icons.help_outline, title: context.l10n.pageNotFound);
}
