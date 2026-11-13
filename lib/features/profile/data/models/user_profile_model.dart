import 'package:sabor_politecnico/core/domain/tipo_cliente.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/profile/domain/entities/user_profile.dart';

/// `GET /perfil` y `PUT /perfil` (este último sin `foto_actualizada_en`).
abstract final class UserProfileModel {
  static UserProfile fromJson(Object? json) {
    if (json case {
      'identificacion': final String identificacion,
      'correo_electronico': final String correo,
    }) {
      final foto = json['foto_actualizada_en'];
      return UserProfile(
        identificacion: identificacion,
        nombres: json['nombres'] as String? ?? '',
        apellidos: json['apellidos'] as String? ?? '',
        correo: correo,
        telefono: json['telefono'] as String?,
        tipoCliente: TipoCliente.tryParse(json['tipo_cliente']),
        fotoActualizadaEn: foto is String ? DateTime.tryParse(foto) : null,
      );
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  static Map<String, dynamic> changesToJson(ProfileChanges changes) => {
    'nombres': changes.nombres,
    'apellidos': changes.apellidos,
    'telefono': changes.telefono,
    if (changes.tipoCliente case final tipo?) 'tipo_cliente': tipo.label,
  };
}
