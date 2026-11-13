import 'package:equatable/equatable.dart';

/// Documentos legales que publica el backend (LOPDP, RNF-21).
enum LegalDocumentType {
  terminos,
  privacidad;

  /// `null` si [value] no es un tipo conocido.
  static LegalDocumentType? tryParse(String? value) {
    for (final type in values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

class LegalSection extends Equatable {
  const LegalSection({required this.titulo, required this.parrafos});

  final String titulo;
  final List<String> parrafos;

  @override
  List<Object?> get props => [titulo, parrafos];
}

class LegalDocument extends Equatable {
  const LegalDocument({
    required this.type,
    required this.titulo,
    required this.version,
    required this.secciones,
  });

  final LegalDocumentType type;
  final String titulo;

  /// Fecha de la versión (AAAA-MM-DD).
  final String version;
  final List<LegalSection> secciones;

  @override
  List<Object?> get props => [type, titulo, version, secciones];
}
