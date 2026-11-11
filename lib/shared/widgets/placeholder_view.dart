import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

/// Pantalla temporal para rutas cuyo feature aún no está implementado.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({
    required this.title,
    this.showLogout = false,
    super.key,
  });

  final String title;

  /// Muestra un botón para cerrar sesión (útil mientras no existe Perfil).
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (showLogout)
            IconButton(
              tooltip: 'Cerrar sesión',
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<SessionCubit>().end(),
            ),
        ],
      ),
      body: Center(child: Text('En construcción', style: textTheme.bodyLarge)),
    );
  }
}
