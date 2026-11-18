import 'package:flutter/material.dart';

/// Colores de marca de SaborHub (tema claro).
///
/// Paleta 60/30/10: crema clásica (#EEE2CB) de base, verde abeto (#1B4532)
/// de marca y rojo tomate (#EE4129) como acento escaso. Especificación,
/// reglas de uso y contraste verificado: `docs/design/paleta.md`.
///
/// Las vistas no usan estas constantes directamente: leen `context.colors`
/// (`AppPalette`), que cambia entre claro y oscuro según el sistema.
abstract final class AppColors {
  // Fondos (crema clásica, 60 %)
  static const bgPrimary = Color(0xFFEEE2CB);
  static const bgSecondary = Color(0xFFF8F2E6);
  static const bgTertiary = Color(0xFFE3D3B4);

  // Marca (verde abeto, 30 %)
  static const accent = Color(0xFF1B4532);
  static const onAccent = Color(0xFFF8F2E6);
  static const accentHover = Color(0xFF12301F);
  static const accentLight = Color(0xFF2F6B4D);
  static const accentMuted = Color(0x1A1B4532); // 10 %

  // Acento (rojo tomate, 10 %): contador del carrito, precios y totales.
  static const highlight = Color(0xFFEE4129);
  static const onHighlight = Color(0xFFFFFFFF);
  // Tomate oscurecido para texto: el tomate puro no llega a 4,5:1 sobre crema.
  static const highlightText = Color(0xFFB12A16);
  static const highlightMuted = Color(0x1FEE4129); // 12 %

  // Texto
  static const textPrimary = Color(0xFF1F2A24);
  static const textSecondary = Color(0xFF4B5A50);
  static const textMuted = Color(0xFF5A6559);

  // Bordes
  static const border = Color(0xFFCDBB97);

  // Estados (danger es rojo vino, distinto del tomate de acento)
  static const success = Color(0xFF2D7A4C);
  static const successMuted = Color(0x1A2D7A4C);
  static const warning = Color(0xFF9A5B00);
  static const warningMuted = Color(0x1A9A5B00);
  static const danger = Color(0xFF9F1D1D);
  static const dangerMuted = Color(0x1A9F1D1D);
  static const info = Color(0xFF2A65A8);
  static const infoMuted = Color(0x1A2A65A8);

  // Deshabilitado
  static const disabledBg = Color(0xFFDDD1BA);
  static const disabledText = Color(0xFF625B4C);
}

/// Variante oscura: fondos verde abeto muy oscuros; la crema pasa a ser el
/// color de marca y el tomate se aclara para mantener el contraste.
abstract final class AppColorsDark {
  static const bgPrimary = Color(0xFF0E1C15);
  static const bgSecondary = Color(0xFF15281E);
  static const bgTertiary = Color(0xFF1F3629);

  static const accent = Color(0xFFEEE2CB); // crema de marca
  static const onAccent = Color(0xFF1B4532); // verde abeto
  static const accentHover = Color(0xFFF8F2E6);
  static const accentLight = Color(0xFFA9C7B5);
  static const accentMuted = Color(0x29EEE2CB); // 16 %

  static const highlight = Color(0xFFF2553D);
  static const onHighlight = Color(0xFF0E1C15);
  static const highlightText = Color(0xFFFF8470);
  static const highlightMuted = Color(0x2EF2553D); // 18 %

  static const textPrimary = Color(0xFFF1E9DA);
  static const textSecondary = Color(0xFFC4BBA8);
  static const textMuted = Color(0xFFA39B88);

  static const border = Color(0xFF35503F);

  static const success = Color(0xFF6CC795);
  static const successMuted = Color(0x266CC795);
  static const warning = Color(0xFFF2B65A);
  static const warningMuted = Color(0x26F2B65A);
  static const danger = Color(0xFFFF9A90);
  static const dangerMuted = Color(0x26FF9A90);
  static const info = Color(0xFF8BBCEB);
  static const infoMuted = Color(0x268BBCEB);

  static const disabledBg = Color(0xFF2C4436);
  static const disabledText = Color(0xFF9A9484);
}
