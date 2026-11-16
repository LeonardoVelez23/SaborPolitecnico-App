import 'package:flutter/widgets.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

/// Avisa a [SessionCubit] cada toque en la pantalla y los cambios de primer
/// a segundo plano, para cerrar la sesión por inactividad.
class SessionActivity extends StatefulWidget {
  const SessionActivity({
    required this.session,
    required this.child,
    super.key,
  });

  final SessionCubit session;
  final Widget child;

  @override
  State<SessionActivity> createState() => _SessionActivityState();
}

class _SessionActivityState extends State<SessionActivity>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        widget.session.appPaused();
      case AppLifecycleState.resumed:
        widget.session.appResumed();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => widget.session.userActivity(),
    child: widget.child,
  );
}
