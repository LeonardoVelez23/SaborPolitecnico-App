import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_registrar.dart';
import 'package:sabor_politecnico/shared/widgets/app_snack_bar.dart';

/// Avisos del pedido en las pantallas del cliente (RF-46, RF-47):
///
/// - al entrar registra el dispositivo (si hay permiso y el cliente quiere);
/// - abre el pedido de un aviso tocado, también el que abrió la app;
/// - con la app abierta, avisa con un SnackBar ("Ver") y llama a
///   [onMessage] para recargar los pedidos.
class PushNotificationsListener extends StatefulWidget {
  const PushNotificationsListener({
    required this.push,
    required this.child,
    this.onMessage,
    super.key,
  });

  final PushNotifications push;
  final VoidCallback? onMessage;
  final Widget child;

  @override
  State<PushNotificationsListener> createState() =>
      _PushNotificationsListenerState();
}

class _PushNotificationsListenerState extends State<PushNotificationsListener> {
  StreamSubscription<int>? _opened;
  StreamSubscription<PushMessage>? _foreground;

  @override
  void initState() {
    super.initState();
    final push = widget.push;
    unawaited(push.clientSessionStarted());
    _opened = push.pendingOrders.listen((_) => _openPending());
    _foreground = push.foregroundMessages.listen(_show);
    // Aviso tocado antes de iniciar sesión (app cerrada).
    if (push.pendingOrder != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    }
  }

  void _openPending() {
    final id = widget.push.pendingOrder;
    if (id == null || !mounted) return;
    widget.push.orderOpened();
    GoRouter.of(context).go(AppRoutes.orderDetail(id));
  }

  void _show(PushMessage message) {
    if (!mounted || message.isCatalog) return;
    widget.onMessage?.call();
    final l10n = context.l10n;
    final id = message.orderId;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showAppSnackBar(
        content: Text(message.body ?? l10n.pushOrderUpdated),
        action: id == null
            ? null
            : SnackBarAction(
                label: l10n.pushView,
                onPressed: () =>
                    GoRouter.of(context).go(AppRoutes.orderDetail(id)),
              ),
      );
  }

  @override
  void dispose() {
    unawaited(_opened?.cancel());
    unawaited(_foreground?.cancel());
    widget.push.clientSessionEnded();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Tras el primer pedido, explica para qué sirven los avisos y pide el
/// permiso del sistema. Solo una vez: si el cliente dice "Ahora no" o niega
/// el permiso, no se insiste (se activa desde Perfil).
Future<void> maybeAskForPushPermission(
  BuildContext context,
  PushPrompt push, {
  String? title,
  String? message,
}) async {
  if (!await push.shouldAsk() || !context.mounted) return;
  final l10n = context.l10n;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: Text(title ?? l10n.pushAskTitle),
      content: Text(message ?? l10n.pushAskMessage),
      actions: [
        TextButton(
          key: const Key('push_ask_decline'),
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.pushAskDecline),
        ),
        FilledButton(
          key: const Key('push_ask_accept'),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.pushAskAccept),
        ),
      ],
    ),
  );
  if (accepted ?? false) {
    await push.ask();
  } else {
    await push.declineAsk();
  }
}
