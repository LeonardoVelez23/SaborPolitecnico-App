import 'package:intl/intl.dart';
import 'package:sabor_politecnico/l10n/app_localizations.dart';

/// "a 350 m" o "a 1,2 km" (con la coma o el punto del idioma). Los metros
/// se redondean a decenas: la ubicación es aproximada.
String branchDistanceLabel(AppLocalizations l10n, double meters) {
  if (meters < 1000) {
    final rounded = (meters / 10).round() * 10;
    return l10n.branchDistanceMeters(rounded < 10 ? 10 : rounded);
  }
  final km = NumberFormat.decimalPatternDigits(
    locale: l10n.localeName,
    decimalDigits: meters < 100000 ? 1 : 0,
  ).format(meters / 1000);
  return l10n.branchDistanceKm(km);
}
