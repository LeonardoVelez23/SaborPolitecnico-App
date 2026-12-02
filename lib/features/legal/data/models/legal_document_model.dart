import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/legal/domain/entities/legal_document.dart';

/// `GET /legal/:tipo` → `{tipo, titulo, version, secciones: [{titulo, parrafos}]}`.
abstract final class LegalDocumentModel {
  static LegalDocument fromJson(Object? json) {
    if (json case {
      'tipo': final String tipo,
      'titulo': final String titulo,
      'version': final String version,
      'secciones': final List<dynamic> secciones,
    }) {
      final type = LegalDocumentType.tryParse(tipo);
      if (type != null) {
        return LegalDocument(
          type: type,
          titulo: titulo,
          version: version,
          secciones: [
            for (final s in secciones)
              if (s case {
                'titulo': final String t,
                'parrafos': final List<dynamic> p,
              })
                LegalSection(
                  titulo: t,
                  parrafos: p.whereType<String>().toList(),
                ),
          ],
        );
      }
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }
}
