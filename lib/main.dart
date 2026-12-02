import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/auth/firebase_social_sign_in.dart';
import 'package:sabor_politecnico/core/auth/social_sign_in.dart';
import 'package:sabor_politecnico/core/config/firebase_remote_values.dart';
import 'package:sabor_politecnico/core/config/remote_app_config.dart';
import 'package:sabor_politecnico/core/constants/image_credits.dart';
import 'package:sabor_politecnico/core/crash/crash_reporter.dart';
import 'package:sabor_politecnico/core/crash/firebase_crash_reporter.dart';
import 'package:sabor_politecnico/core/network/http_cache_store.dart';
import 'package:sabor_politecnico/core/push/firebase_push_messaging.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/features/auth/domain/usecases/sign_out_social_on_session_end.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/firebase_options.dart';

/// Tiempo mínimo del splash de Flutter, para que el paso al login se vea
/// como una sola animación y no como un parpadeo.
const splashMinimum = Duration(milliseconds: 650);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Proyecto de Firebase saborhub-74a63 (generado con `flutterfire configure`).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Reportes de fallos (RNF-23): la recolección empieza apagada (manifiesto)
  // y se enciende según la preferencia del cliente, nunca en depuración.
  final crashReporter = FirebaseCrashReporter();
  installCrashHandlers(crashReporter);

  final appConfig = RemoteAppConfig(
    FirebaseRemoteValues(),
    installedBuild: installedBuildNumber,
  );
  // Notificaciones push (RF-46): canal "pedidos" y avisos tocados.
  final pushMessaging = FirebasePushMessaging();
  unawaited(pushMessaging.init());

  configureDependencies(
    httpCacheStore: FileHttpCacheStore(getApplicationCacheDirectory),
    appConfig: appConfig,
    crashReporter: crashReporter,
    pushMessaging: pushMessaging,
    // Ingreso con Google (RF-49) por Firebase Authentication.
    socialSignIn: FirebaseSocialSignIn(),
  );
  // Al cerrar o vencer la sesión también se cierra la de Google.
  signOutSocialOnSessionEnd(
    sl<SessionCubit>().stream,
    sl<SocialSignIn>().signOut,
  );
  unawaited(sl<PushNotifications>().start());
  unawaited(sl<CrashReportingSettings>().apply());
  LicenseRegistry.addLicense(imageCreditLicenses);

  // El splash se ve un instante (aparece el nombre) mientras se lee Remote
  // Config (máximo 3 s, RN-35); luego se decide a dónde ir.
  unawaited(
    Future.wait([
      Future<void>.delayed(splashMinimum),
      appConfig.load(),
    ]).then((_) => sl<SessionCubit>().restore()),
  );
  runApp(const SaborPolitecnicoApp());
}
