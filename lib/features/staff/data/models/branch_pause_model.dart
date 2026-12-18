import 'package:sabor_politecnico/features/staff/domain/entities/branch_pause.dart';

/// Pausa de `GET /sucursales/:id`: `pausada_hasta` (ISO 8601 o `null`) y
/// `motivo_pausa`. Cualquier otra cosa es «sin pausa».
abstract final class BranchPauseModel {
  static BranchPause fromJson(Object? json) {
    if (json is! Map) return BranchPause.none;
    final until = switch (json['pausada_hasta']) {
      final String iso => DateTime.tryParse(iso)?.toLocal(),
      _ => null,
    };
    if (until == null) return BranchPause.none;
    final reason = switch (json['motivo_pausa']) {
      final String text when text.trim().isNotEmpty => text.trim(),
      _ => null,
    };
    return BranchPause(until: until, reason: reason);
  }
}
