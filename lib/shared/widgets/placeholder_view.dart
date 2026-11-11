import 'package:flutter/material.dart';

/// Pantalla temporal para rutas cuyo feature aún no está implementado.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('En construcción', style: textTheme.bodyLarge)),
    );
  }
}
