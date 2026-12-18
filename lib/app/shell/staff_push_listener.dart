import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';
import 'package:sabor_politecnico/features/notifications/presentation/widgets/push_notifications_listener.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Avisos de pedidos demorados en las pantallas del personal (RF-102). Solo
/// se monta para quien los recibe (admin de sucursal, cajero y empleado con
/// sucursal):
///
/// - al entrar registra el dispositivo (si hay permiso y el personal quiere)
///   y, la primera vez, explica y pide el permiso (una sola vez);
/// - abre Pedidos con el aviso tocado, también el que abrió la app;
/// - con la app abierta, avisa con un SnackBar («Ver») y llama a [onMessage]
///   para recargar los pedidos.
///
/// Es el único lugar que une el aviso con la ruta del personal: el router
/// (`redirectFor`) sigue decidiendo si la sesión puede entrar.
class StaffPushListener extends StatefulWidget {
  const StaffPushListener({
    required this.push,
    required this.registrar,
    required this.child,
    this.onMessage,
    super.key,
  });

  /// Recibe los avisos tocados y los de primer plano.
  final PushNotifications push;

  /// Registro del token del personal.
  final PushRegistrar registrar;
  final VoidCallback? onMessage;
  final Widget child;

  @override
  State<StaffPushListener> createState() => _StaffPushListenerState();
}

class _StaffPushListenerState extends State<StaffPushListener> {
  StreamSubscription<void>? _opened;
  StreamSubscription<PushMessage>? _foreground;

  @override
  void initState() {
    super.initState();
    final push = widget.push;
    unawaited(_registerAndAsk());
    _opened = push.staffAlertsOpened.listen((_) => _openPending());
    _foreground = push.staffForegroundMessages.listen(_show);
    // Aviso tocado antes de iniciar sesión (app cerrada).
    if (push.hasPendingStaffAlert) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    }
  }

  Future<void> _registerAndAsk() async {
    await widget.registrar.sessionStarted();
    if (!mounted) return;
    final l10n = context.l10n;
    await maybeAskForPushPermission(
      context,
      widget.registrar,
      title: l10n.staffDelayAskTitle,
      message: l10n.staffDelayAskMessage,
    );
  }

  void _goToOrders() =>
      GoRouter.of(context).go(AppRoutes.staffTab(StaffTab.pedidos));

  void _openPending() {
    if (!widget.push.hasPendingStaffAlert || !mounted) return;
    widget.push.staffAlertOpened();
    _goToOrders();
  }

  void _show(PushMessage message) {
    if (!mounted) return;
    widget.onMessage?.call();
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showAppSnackBar(
        content: Text(message.body ?? l10n.staffDelayPushFallback),
        action: SnackBarAction(label: l10n.pushView, onPressed: _goToOrders),
      );
  }

  @override
  void dispose() {
    unawaited(_opened?.cancel());
    unawaited(_foreground?.cancel());
    widget.registrar.sessionEnded();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
