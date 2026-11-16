import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/constants/image_credits.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  LicenseRegistry.addLicense(imageCreditLicenses);
  unawaited(sl<SessionCubit>().restore());
  runApp(const SaborPolitecnicoApp());
}
