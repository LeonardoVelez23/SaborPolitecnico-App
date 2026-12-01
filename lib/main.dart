import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/constants/image_credits.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/firebase_options.dart';

/// Tiempo mínimo del splash de Flutter, para que el paso al login se vea
/// como una sola animación y no como un parpadeo.
const splashMinimum = Duration(milliseconds: 650);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Proyecto de Firebase saborhub-74a63 (generado con `flutterfire configure`).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  configureDependencies();
  LicenseRegistry.addLicense(imageCreditLicenses);
  // El splash se ve un instante (aparece el nombre) antes de ir al login.
  unawaited(
    Future<void>.delayed(
      splashMinimum,
    ).then((_) => sl<SessionCubit>().restore()),
  );
  runApp(const SaborPolitecnicoApp());
}
