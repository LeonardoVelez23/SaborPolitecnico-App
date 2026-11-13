import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/core/constants/app_assets.dart';

/// Pantalla de inicio mientras se restaura la sesión.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // El logo tiene fondo blanco: el splash es blanco también en oscuro.
      backgroundColor: context.colors.logoBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AppAssets.logo,
                width: 280,
                semanticLabel: context.l10n.appTitle,
              ),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: AppPalette.light.accent),
            ],
          ),
        ),
      ),
    );
  }
}
