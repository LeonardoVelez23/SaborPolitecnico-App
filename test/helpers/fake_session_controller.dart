import 'package:sabor_politecnico/core/session/expiry_scheduler.dart';
import 'package:sabor_politecnico/core/session/inactivity_watcher.dart';
import 'package:sabor_politecnico/core/session/session_controller.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

/// Crea un [SessionCubit] listo para tests con sus colaboradores por defecto.
SessionCubit createTestSessionCubit(
  TokenStorage storage, {
  Duration inactivityTimeout = const Duration(minutes: 10),
  Duration staffInactivityTimeout = const Duration(minutes: 15),
  DateTime Function()? now,
}) => SessionCubit(
  storage,
  expiryScheduler: ExpiryScheduler(now: now),
  inactivityWatcher: InactivityWatcher(
    inactivityTimeout: inactivityTimeout,
    staffInactivityTimeout: staffInactivityTimeout,
    now: now,
  ),
);

/// Doble ligero de [SessionController] para tests de ViewModels sin Cubit.
class FakeSessionController implements SessionController {
  String? token;
  SessionUser? _user;
  int endCount = 0;

  @override
  SessionUser? get user => _user;

  @override
  Future<void> start(String token, {SessionUser? user}) async {
    this.token = token;
    _user = user;
  }

  @override
  Future<void> end() async {
    token = null;
    _user = null;
    endCount++;
  }
}
