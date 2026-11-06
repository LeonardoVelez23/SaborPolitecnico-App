import 'package:flutter/material.dart';

/// Colores de marca de Sabor Politécnico.
///
/// Fuente: variables `:root` de `logrod_frontend/src/styles.css`.
/// Mantener sincronizado con el frontend web y con AGENTS.md.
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
