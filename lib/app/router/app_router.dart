import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/stream_listenable.dart';
import 'package:sabor_politecnico/app/splash/splash_view.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/shared/widgets/placeholder_view.dart';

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
    // TODO(auth): reemplazar por LoginView.
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) =>
          const PlaceholderView(title: 'Iniciar sesión'),
    ),
    // TODO(menu): reemplazar por MenuView.
    GoRoute(
      path: AppRoutes.menu,
      builder: (context, state) => const PlaceholderView(title: 'Menú'),
    ),
  ],
);

/// Decide a dónde redirigir según la sesión. Devuelve `null` si no hay cambio.
String? redirectFor(SessionStatus status, String location) {
  switch (status) {
    case SessionStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SessionStatus.unauthenticated:
      return AppRoutes.public.contains(location) ? null : AppRoutes.login;
    case SessionStatus.authenticated:
      final isEntry =
          location == AppRoutes.splash || AppRoutes.public.contains(location);
      return isEntry ? AppRoutes.menu : null;
  }
}
