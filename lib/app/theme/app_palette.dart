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
  });

  static const light = AppPalette(
    bgPrimary: AppColors.bgPrimary,
    bgSecondary: AppColors.bgSecondary,
    bgTertiary: AppColors.bgTertiary,
    accent: AppColors.accent,
    onAccent: Colors.white,
    accentLight: AppColors.accentLight,
    accentMuted: AppColors.accentMuted,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    border: AppColors.border,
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
  );

  static const dark = AppPalette(
    bgPrimary: AppColorsDark.bgPrimary,
    bgSecondary: AppColorsDark.bgSecondary,
    bgTertiary: AppColorsDark.bgTertiary,
    accent: AppColorsDark.accent,
    onAccent: AppColorsDark.bgPrimary,
    accentLight: AppColorsDark.accentLight,
    accentMuted: AppColorsDark.accentMuted,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textMuted: AppColorsDark.textMuted,
    border: AppColorsDark.border,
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
