import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_router.dart';
import 'package:sabor_politecnico/app/session_activity.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/config/app_config.dart';
import 'package:sabor_politecnico/core/config/remote_settings.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/shared/widgets/remote_image_provider_scope.dart';

class SaborPolitecnicoApp extends StatefulWidget {
  const SaborPolitecnicoApp({super.key});

  @override
  State<SaborPolitecnicoApp> createState() => _SaborPolitecnicoAppState();
}

class _SaborPolitecnicoAppState extends State<SaborPolitecnicoApp> {
  late final SessionCubit _session = sl<SessionCubit>();
  late final GoRouter _router = createRouter(
    _session,
    dependencies: sl<AppRouterDependencies>(),
    updateRequired: () => sl<AppConfig>().update == UpdateRequirement.required,
  )..routerDelegate.addListener(_reportRoute);

  /// Ruta actual como clave de los reportes de fallos (sin datos personales).
  void _reportRoute() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    unawaited(sl<CrashReporter>().setKey(CrashKeys.route, path));
  }

  @override
  void dispose() {
    _router
      ..routerDelegate.removeListener(_reportRoute)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RemoteImageProviderScope(
    provider: sl<RemoteImageProvider>(),
    child: BlocProvider.value(
      value: _session,
      child: SessionActivity(
        session: _session,
        child: MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          // Idioma del dispositivo; si no es uno de estos, español (el primero).
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          // Claro u oscuro según el sistema.
          themeMode: ThemeMode.system,
          routerConfig: _router,
        ),
      ),
    ),
  );
}
