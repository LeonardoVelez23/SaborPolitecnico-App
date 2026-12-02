import 'package:flutter/widgets.dart';

/// Pausa la recarga de las pantallas del personal cuando la app no está en
/// primer plano y la reanuda (con una recarga) al volver.
class StaffAutoRefresh extends StatefulWidget {
  const StaffAutoRefresh({
    required this.onPause,
    required this.onResume,
    required this.child,
    super.key,
  });

  final VoidCallback onPause;
  final VoidCallback onResume;
  final Widget child;

  @override
  State<StaffAutoRefresh> createState() => _StaffAutoRefreshState();
}

class _StaffAutoRefreshState extends State<StaffAutoRefresh> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: () => widget.onPause(),
      onShow: () => widget.onResume(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
