import 'package:flutter/material.dart';

/// Colores de marca de Sabor Politécnico (tema claro).
///
/// Fuente: variables `:root` de `logrod_frontend/src/styles.css`.
/// Mantener sincronizado con el frontend web y con AGENTS.md.
///
/// Las vistas no usan estas constantes directamente: leen `context.colors`
/// (`AppPalette`), que cambia entre claro y oscuro según el sistema.
abstract final class AppColors {
  // Fondos
  static const bgPrimary = Color(0xFFF9F9FF); // --bg-primary
  static const bgSecondary = Color(0xFFFFFFFF); // --bg-secondary
  static const bgTertiary = Color(0xFFEDF2F7); // --bg-tertiary

  // Acento (color principal de marca)
  static const accent = Color(0xFF1A365D); // --accent
  static const accentHover = Color(0xFF0F233F); // --accent-hover
  static const accentLight = Color(0xFF4A6FA5); // --accent-light
  static const accentMuted = Color(0x141A365D); // --accent-muted (8%)

  // Texto
  static const textPrimary = Color(0xFF111C2C); // --text-primary
  static const textSecondary = Color(0xFF4A5568); // --text-secondary
  static const textMuted = Color(0xFF718096); // --text-muted

  // Bordes
  static const border = Color(0xFFE2E8F0); // --border-color

  // Estados
  static const success = Color(0xFF10B981); // --success
  static const successMuted = Color(0x1A10B981);
  static const warning = Color(0xFFF6AD55); // --warning
  static const warningMuted = Color(0x1AF6AD55);
  static const danger = Color(0xFFEF4444); // --danger
  static const dangerMuted = Color(0x1AEF4444);
  static const info = Color(0xFF3182CE); // --info
  static const infoMuted = Color(0x1A3182CE);

  // Deshabilitado (botones .btn:disabled)
  static const disabledBg = Color(0xFFCBD5E1);
  static const disabledText = Color(0xFF64748B);
}

/// Variante oscura (la web no la define). Fondos azul noche, acento de marca
/// aclarado para que contraste sobre fondo oscuro.
abstract final class AppColorsDark {
  static const bgPrimary = Color(0xFF0B1220);
  static const bgSecondary = Color(0xFF111C2C); // --text-primary de la web
  static const bgTertiary = Color(0xFF1C2A3E);

  static const accent = Color(0xFF8FB3E6); // azul de marca aclarado
  static const accentHover = Color(0xFFB3CCF0);
  static const accentLight = Color(0xFF6E93C9);
  static const accentMuted = Color(0x298FB3E6); // 16 %

  static const textPrimary = Color(0xFFE8EDF5);
  static const textSecondary = Color(0xFFA9B6C8);
  static const textMuted = Color(0xFF7D8BA0);

  static const border = Color(0xFF2A3A52);

  static const success = Color(0xFF34D399);
  static const successMuted = Color(0x2634D399);
  static const warning = Color(0xFFF6AD55); // naranja del logo
  static const warningMuted = Color(0x26F6AD55);
  static const danger = Color(0xFFF87171);
  static const dangerMuted = Color(0x26F87171);
  static const info = Color(0xFF63B3ED);
  static const infoMuted = Color(0x2663B3ED);

  static const disabledBg = Color(0xFF2A3A52);
  static const disabledText = Color(0xFF7D8BA0);
}
