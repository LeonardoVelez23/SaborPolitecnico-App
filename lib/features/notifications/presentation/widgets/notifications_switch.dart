import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/notifications/presentation/viewmodels/notifications_settings_viewmodel.dart';

/// Textos propios de un interruptor de avisos.
class NotificationsSwitchCopy {
  const NotificationsSwitchCopy({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

/// "Avisos de mis pedidos" (RF-47). Si el sistema los bloquea, lo dice y
/// lleva a los ajustes del teléfono. Al volver de ellos se relee el permiso.
class NotificationsSwitch extends StatefulWidget {
  const NotificationsSwitch({this.copy, super.key});

  /// Textos del interruptor; por omisión, los de los avisos de pedidos del
  /// cliente.
  final NotificationsSwitchCopy? copy;

  @override
  State<NotificationsSwitch> createState() => _NotificationsSwitchState();
}

class _NotificationsSwitchState extends State<NotificationsSwitch> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(context.read<NotificationsSettingsViewModel>().load()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotificationsSettingsViewModel>().state;
    final viewModel = context.read<NotificationsSettingsViewModel>();
    final l10n = context.l10n;
    return SwitchListTile(
      key: const Key('notifications_switch'),
      secondary: const Icon(Icons.notifications_outlined),
      title: Text(widget.copy?.title ?? l10n.pushSettingTitle),
      subtitle: Text(
        state.blockedBySystem
            ? l10n.pushSettingBlocked
            : widget.copy?.subtitle ?? l10n.pushSettingSubtitle,
      ),
      value: state.active,
      onChanged: !state.loaded || state.busy
          ? null
          : (value) => unawaited(
              // Querer los avisos pero tenerlos bloqueados: a los ajustes.
              value && state.blockedBySystem
                  ? viewModel.openSettings()
                  : viewModel.setEnabled(enabled: value),
            ),
    );
  }
}
