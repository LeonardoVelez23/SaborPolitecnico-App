import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';

/// Sucursal de `GET /sucursales`: `{id, nombre, direccion, telefono,
/// horario, abierta, restaurante: {id, nombre}}`.
abstract final class BranchModel {
  static const _invalid = ServerException.of(MessageCode.unexpectedResponse);

  static List<Branch> listFromJson(Object? json) {
    if (json is! List) throw _invalid;
    return [for (final item in json) fromJson(item)];
  }

  static Branch fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'nombre': final String nombre,
      'direccion': final String direccion,
      'abierta': final bool abierta,
      'restaurante': {
        'id': final int restauranteId,
        'nombre': final String restauranteNombre,
      },
    }) {
      final telefono = json['telefono'];
      return Branch(
        id: id,
        nombre: nombre,
        direccion: direccion,
        restauranteId: restauranteId,
        restauranteNombre: restauranteNombre,
        abierta: abierta,
        telefono: telefono is String && telefono.isNotEmpty ? telefono : null,
      );
    }
    throw _invalid;
  }
}
