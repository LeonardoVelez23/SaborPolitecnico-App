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
        fotoActualizadaEn: foto is String ? DateTime.tryParse(foto) : null,
        // `PUT /perfil` no lo trae: sin el dato, tiene contraseña.
        hasPassword: json['clave_propia'] != false,
      );
    }
    throw const ServerException.of(MessageCode.unexpectedResponse);
  }

  static Map<String, dynamic> changesToJson(ProfileChanges changes) => {
    'nombres': changes.nombres,
    'apellidos': changes.apellidos,
    'telefono': changes.telefono,
  };
}
