import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_colors.dart';

/// Colores de la app según el tema activo (claro u oscuro).
///
/// En las vistas: `context.colors.textSecondary`, nunca `AppColors` ni
/// colores sueltos.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentLight,
    required this.accentMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.borderStrong,
    required this.onDanger,
    required this.success,
    required this.successMuted,
    required this.warning,
    required this.warningMuted,
    required this.danger,
    required this.dangerMuted,
    required this.info,
    required this.infoMuted,
    required this.disabledBg,
    required this.disabledText,
    required this.logoBackground,
    required this.highlight,
    required this.onHighlight,
    required this.highlightText,
    required this.highlightMuted,
  });

  static const light = AppPalette(
    bgPrimary: AppColors.bgPrimary,
    bgSecondary: AppColors.bgSecondary,
    bgTertiary: AppColors.bgTertiary,
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    accentLight: AppColors.accentLight,
    accentMuted: AppColors.accentMuted,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    border: AppColors.border,
    borderStrong: AppColors.borderStrong,
    onDanger: AppColors.onDanger,
    success: AppColors.success,
    successMuted: AppColors.successMuted,
    warning: AppColors.warning,
    warningMuted: AppColors.warningMuted,
    danger: AppColors.danger,
    dangerMuted: AppColors.dangerMuted,
    info: AppColors.info,
    infoMuted: AppColors.infoMuted,
    disabledBg: AppColors.disabledBg,
    disabledText: AppColors.disabledText,
    logoBackground: Colors.white,
    highlight: AppColors.highlight,
    onHighlight: AppColors.onHighlight,
    highlightText: AppColors.highlightText,
    highlightMuted: AppColors.highlightMuted,
  );

  static const dark = AppPalette(
    bgPrimary: AppColorsDark.bgPrimary,
    bgSecondary: AppColorsDark.bgSecondary,
    bgTertiary: AppColorsDark.bgTertiary,
    accent: AppColorsDark.accent,
    onAccent: AppColorsDark.onAccent,
    accentLight: AppColorsDark.accentLight,
    accentMuted: AppColorsDark.accentMuted,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textMuted: AppColorsDark.textMuted,
    border: AppColorsDark.border,
    borderStrong: AppColorsDark.borderStrong,
    onDanger: AppColorsDark.onDanger,
    success: AppColorsDark.success,
    successMuted: AppColorsDark.successMuted,
    warning: AppColorsDark.warning,
    warningMuted: AppColorsDark.warningMuted,
    danger: AppColorsDark.danger,
    dangerMuted: AppColorsDark.dangerMuted,
    info: AppColorsDark.info,
    infoMuted: AppColorsDark.infoMuted,
    disabledBg: AppColorsDark.disabledBg,
    disabledText: AppColorsDark.disabledText,
    // El logo es un JPG con fondo blanco: en oscuro va sobre una tarjeta
    // blanca.
    logoBackground: Colors.white,
    highlight: AppColorsDark.highlight,
    onHighlight: AppColorsDark.onHighlight,
    highlightText: AppColorsDark.highlightText,
    highlightMuted: AppColorsDark.highlightMuted,
  );

  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color accent;

  /// Texto e íconos sobre [accent].
  final Color onAccent;
  final Color accentLight;
  final Color accentMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;

  /// Contorno de campos y controles: ≥3:1 sobre los fondos (WCAG 1.4.11).
  final Color borderStrong;

  /// Texto e íconos sobre [danger].
  final Color onDanger;
  final Color success;
  final Color successMuted;
  final Color warning;
  final Color warningMuted;
  final Color danger;
  final Color dangerMuted;
  final Color info;
  final Color infoMuted;
  final Color disabledBg;
  final Color disabledText;
  final Color logoBackground;

  /// Acento tomate (10 %): insignias e íconos destacados, nunca texto normal.
  final Color highlight;

  /// Texto e íconos sobre [highlight].
  final Color onHighlight;

  /// Tomate oscurecido para texto (precios y totales); cumple 4,5:1.
  final Color highlightText;
  final Color highlightMuted;

  List<Color> get _all => [
    bgPrimary,
    bgSecondary,
    bgTertiary,
    accent,
    onAccent,
    accentLight,
    accentMuted,
    textPrimary,
    textSecondary,
    textMuted,
    border,
    success,
    successMuted,
    warning,
    warningMuted,
    danger,
    dangerMuted,
    info,
    infoMuted,
    disabledBg,
    disabledText,
    logoBackground,
    highlight,
    onHighlight,
    highlightText,
    highlightMuted,
    borderStrong,
    onDanger,
  ];

  static AppPalette _fromList(List<Color> c) => AppPalette(
    bgPrimary: c[0],
    bgSecondary: c[1],
    bgTertiary: c[2],
    accent: c[3],
    onAccent: c[4],
    accentLight: c[5],
    accentMuted: c[6],
    textPrimary: c[7],
    textSecondary: c[8],
    textMuted: c[9],
    border: c[10],
    success: c[11],
    successMuted: c[12],
    warning: c[13],
    warningMuted: c[14],
    danger: c[15],
    dangerMuted: c[16],
    info: c[17],
    infoMuted: c[18],
    disabledBg: c[19],
    disabledText: c[20],
    logoBackground: c[21],
    highlight: c[22],
    onHighlight: c[23],
    highlightText: c[24],
    highlightMuted: c[25],
    borderStrong: c[26],
    onDanger: c[27],
  );

  // Las paletas son fijas: copyWith solo existe porque ThemeExtension lo pide.
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    final a = _all;
    final b = other._all;
    return _fromList([
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ]);
  }
}

extension AppPaletteContext on BuildContext {
  /// Colores del tema activo.
  ///
  /// Si el tema no trae la paleta (p. ej. en un test con un `MaterialApp`
  /// sin `AppTheme`), usa la que corresponde al brillo.
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
