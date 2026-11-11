import 'package:flutter/material.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';

/// Pantalla de inicio mientras se restaura la sesión.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      // El logo tiene fondo blanco: se usa el mismo color de superficie.
      backgroundColor: colors.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AppAssets.logo,
                width: 280,
                semanticLabel: 'Sabor Politécnico',
              ),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
