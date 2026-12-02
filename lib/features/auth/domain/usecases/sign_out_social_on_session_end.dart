import 'dart:async';

import 'package:sabor_politecnico/core/session/session_status.dart';

/// Al cerrar la sesión de la app (cerrar sesión, vencimiento o un 401)
/// también se cierra la de Google y Firebase, así la próxima vez se puede
/// elegir otra cuenta (DERCAS 13.5). Se conecta una vez en `main`.
StreamSubscription<SessionStatus> signOutSocialOnSessionEnd(
  Stream<SessionStatus> statuses,
  Future<void> Function() signOut,
) => statuses
    .where(
      (s) => s == SessionStatus.unauthenticated || s == SessionStatus.expired,
    )
    .listen((_) => unawaited(signOut()));
