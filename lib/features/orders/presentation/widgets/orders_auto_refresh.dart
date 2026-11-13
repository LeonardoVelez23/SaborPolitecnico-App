import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/features/orders/presentation/viewmodels/orders_viewmodel.dart';

/// Pausa la actualización de Mis pedidos cuando la app no está en primer
/// plano y la reanuda al volver (ahorra datos y batería).
class OrdersAutoRefresh extends StatefulWidget {
  const OrdersAutoRefresh({required this.child, super.key});

  final Widget child;

  @override
  State<OrdersAutoRefresh> createState() => _OrdersAutoRefreshState();
}

class _OrdersAutoRefreshState extends State<OrdersAutoRefresh> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: () => context.read<OrdersViewModel>().pause(),
      onShow: () => context.read<OrdersViewModel>().resume(),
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
