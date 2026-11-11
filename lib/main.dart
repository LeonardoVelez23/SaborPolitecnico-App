import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/app.dart';
import 'package:sabor_politecnico/app/di/injection.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  unawaited(sl<SessionCubit>().restore());
  runApp(const SaborPolitecnicoApp());
}
