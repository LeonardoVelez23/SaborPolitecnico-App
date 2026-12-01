import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/profile/presentation/viewmodels/crash_reports_viewmodel.dart';

/// "Enviar reportes de fallos" (RN-37): activado por defecto.
class CrashReportsSwitch extends StatelessWidget {
  const CrashReportsSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.watch<CrashReportsViewModel>().state;
    return SwitchListTile(
      key: const Key('crash_reports_switch'),
      secondary: const Icon(Icons.bug_report_outlined),
      title: Text(context.l10n.crashReportsTitle),
      subtitle: Text(context.l10n.crashReportsSubtitle),
      value: enabled ?? true,
      onChanged: enabled == null
          ? null
          : (value) => unawaited(
              context.read<CrashReportsViewModel>().setEnabled(enabled: value),
            ),
    );
  }
}
