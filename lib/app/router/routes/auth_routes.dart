import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/app/router/routes/route_helpers.dart';
import 'package:sabor_politecnico/app/splash/splash_view.dart';
import 'package:sabor_politecnico/core/platform/url_launcher.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/app_update/presentation/views/update_required_view.dart';
import 'package:sabor_politecnico/features/auth/domain/entities/social_login.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/recover_password_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_login_viewmodel.dart';
import 'package:sabor_politecnico/features/auth/presentation/viewmodels/social_signup_viewmodels.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/complete_social_registration_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/link_social_account_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/login_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/recover_password_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/views/register_view.dart';
import 'package:sabor_politecnico/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';
import 'package:sabor_politecnico/features/legal/presentation/viewmodels/legal_viewmodel.dart';
import 'package:sabor_politecnico/features/legal/presentation/views/legal_view.dart';

/// Fábricas de ViewModels para las rutas públicas, de autenticación y legales.
/// Se componen exclusivamente en `lib/app/di/injection.dart`.
class AuthRouteFactories {
  const AuthRouteFactories({
    required this.createLogin,
    required this.createRegister,
    required this.createCompleteSocialRegistration,
    required this.createLinkSocialAccount,
    required this.createRecoverPassword,
    required this.createLegal,
    required this.createSocialLogin,
    required this.hasSocialProviders,
    required this.urlLauncher,
  });

  final LoginViewModel Function() createLogin;
  final RegisterViewModel Function() createRegister;
  final CompleteSocialRegistrationViewModel Function()
  createCompleteSocialRegistration;
  final LinkSocialAccountViewModel Function() createLinkSocialAccount;
  final RecoverPasswordViewModel Function() createRecoverPassword;
  final LegalViewModel Function(LegalDocumentType type) createLegal;
  final SocialLoginViewModel Function() createSocialLogin;
  final bool Function() hasSocialProviders;
  final UrlLauncher urlLauncher;
}

/// Rutas de arranque, actualización obligatoria, autenticación y textos legales.
List<RouteBase> authRoutes({
  required SessionCubit session,
  required AuthRouteFactories factories,
}) => [
  GoRoute(
    path: AppRoutes.update,
    pageBuilder: (context, state) => fadeTransitionPage(
      state,
      UpdateRequiredView(open: factories.urlLauncher.openExternal),
    ),
  ),
  GoRoute(
    path: AppRoutes.splash,
    pageBuilder: (context, state) =>
        fadeTransitionPage(state, const SplashView()),
  ),
  GoRoute(
    path: AppRoutes.login,
    // Fundido: el símbolo vuela del splash al login (Hero) sin que la
    // pantalla se deslice.
    pageBuilder: (context, state) => fadeTransitionPage(
      state,
      BlocProvider(
        create: (_) => factories.createLogin()..loadBiometric(),
        child: LoginView(
          sessionExpired: session.state == SessionStatus.expired,
          social: _socialSection(factories),
        ),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.register,
    builder: (context, state) => BlocProvider(
      create: (_) => factories.createRegister()..loadLegalVersion(),
      child: RegisterView(
        social: _socialSection(factories, dividerBelow: true),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.completeRegistration,
    redirect: (context, state) =>
        state.extra is SocialProfile ? null : AppRoutes.login,
    builder: (context, state) => BlocProvider(
      create: (_) =>
          factories.createCompleteSocialRegistration()..loadLegalVersion(),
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
      create: (_) => factories.createLinkSocialAccount(),
      child: LinkSocialAccountView(email: state.extra! as String),
    ),
  ),
  GoRoute(
    path: AppRoutes.recoverPassword,
    builder: (context, state) => BlocProvider(
      create: (_) => factories.createRecoverPassword(),
      child: const RecoverPasswordView(),
    ),
  ),
  GoRoute(
    path: AppRoutes.legal,
    builder: (context, state) {
      final type = LegalDocumentType.tryParse(state.pathParameters['tipo']);
      if (type == null) return const NotFoundView();
      return BlocProvider(
        create: (_) => factories.createLegal(type)..load(),
        child: const LegalView(),
      );
    },
  ),
];

/// "Continuar con Google" del login y del registro (RF-49). Sin proveedores
/// (p. ej. en los tests) no se dibuja nada.
Widget? _socialSection(
  AuthRouteFactories factories, {
  bool dividerBelow = false,
}) {
  if (!factories.hasSocialProviders()) return null;
  return BlocProvider(
    create: (_) => factories.createSocialLogin(),
    child: SocialSignInSection(dividerBelow: dividerBelow),
  );
}
