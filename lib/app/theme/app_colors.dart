import 'package:flutter/material.dart';

/// Colores de marca de SaborHub (tema claro: carbón cálido y naranja brasa).
///
/// Paleta 60/30/10: blanco piedra cálido (#F6F4F0 / #FFFFFF) de base para que
/// destaquen las fotos de comida, carbón cálido (#1C1917) de estructura y
/// naranja brasa (#C8431B) como acento gastronómico.
///
/// Las vistas no usan estas constantes directamente: leen `context.colors`
/// (`AppPalette`), que cambia entre claro y oscuro según el sistema.
abstract final class AppColors {
  // Fondos (blanco cálido / piedra suave, 60 %)
  static const bgPrimary = Color(0xFFF6F4F0);
  static const bgSecondary = Color(0xFFFFFFFF);
  static const bgTertiary = Color(0xFFEBE7E0);

  // Marca / estructura (carbón cálido, 30 %)
  static const accent = Color(0xFF1C1917);
  static const onAccent = Color(0xFFFAF9F7);
  static const accentHover = Color(0xFF2E2926);
  static const accentLight = Color(0xFF44403C);
  static const accentMuted = Color(0x141C1917); // 8 %

  // Acento gastronómico (naranja brasa, 10 %): contador del carrito, precios y totales.
  static const highlight = Color(0xFFC8431B);
  static const onHighlight = Color(0xFFFFFFFF);
  static const highlightText = Color(0xFFB33814);
  static const highlightMuted = Color(0x1FD94E28); // 12 %

  // Texto
  static const textPrimary = Color(0xFF1C1917);
  static const textSecondary = Color(0xFF57534E);
  static const textMuted = Color(0xFF6B6660);

  // Bordes: `border` para divisores y tarjetas; `borderStrong` para el
  // contorno de campos y controles (≥3:1 sobre los tres fondos).
  static const border = Color(0xFFE2DDD5);
  static const borderStrong = Color(0xFF7D766D);

  // Estados (danger en carmesí frío para distinguirse del naranja brasa;
  // success en verde albahaca para "Abierto" / "Listo").
  static const success = Color(0xFF1F633F);
  static const successMuted = Color(0x1A2D6A4F);
  static const warning = Color(0xFF8A4B08);
  static const warningMuted = Color(0x1AB46509);
  static const danger = Color(0xFFB41E32);
  static const onDanger = Color(0xFFFFFFFF);
  static const dangerMuted = Color(0x1AB41E32);
  static const info = Color(0xFF1D568C);
  static const infoMuted = Color(0x1A2563EB);

  // Deshabilitado
  static const disabledBg = Color(0xFFE5E0D8);
  static const disabledText = Color(0xFF6E6860);
}

/// Variante oscura: fondos carbón cálido; hueso cálido como marca y naranja
/// brasa luminoso como acento.
abstract final class AppColorsDark {
  static const bgPrimary = Color(0xFF121110);
  static const bgSecondary = Color(0xFF1C1917);
  static const bgTertiary = Color(0xFF292524);

  static const accent = Color(0xFFF5F3EF); // hueso cálido de marca
  static const onAccent = Color(0xFF1C1917); // carbón cálido
  static const accentHover = Color(0xFFFFFFFF);
  static const accentLight = Color(0xFFC7C1B8);
  static const accentMuted = Color(0x24F5F3EF); // 14 %

  static const highlight = Color(0xFFF2663B);
  static const onHighlight = Color(0xFF121110);
  static const highlightText = Color(0xFFFF8C66);
  static const highlightMuted = Color(0x2EF2663B); // 18 %

  static const textPrimary = Color(0xFFF5F3EF);
  static const textSecondary = Color(0xFFC7C1B8);
  static const textMuted = Color(0xFFA39C93);

  static const border = Color(0xFF332E2B);
  static const borderStrong = Color(0xFF8C857B);

  static const success = Color(0xFF6BD19A);
  static const successMuted = Color(0x266BD19A);
  static const warning = Color(0xFFF4BC5E);
  static const warningMuted = Color(0x26F4BC5E);
  static const danger = Color(0xFFFF8FA0);
  static const onDanger = Color(0xFF121110);
  static const dangerMuted = Color(0x26FF8FA0);
  static const info = Color(0xFF8BBCF0);
  static const infoMuted = Color(0x268BBCF0);

  static const disabledBg = Color(0xFF2E2A27);
  static const disabledText = Color(0xFF9E978E);
}
