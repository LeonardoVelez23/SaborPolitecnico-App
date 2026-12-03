import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';

/// Cuerpos de `POST`/`PUT` según el contrato OpenAPI.
abstract final class PlatformBodies {
  /// `POST /restaurantes`: los opcionales vacíos se omiten.
  static Map<String, dynamic> create(RestaurantInput input) => {
    'nombre': input.nombre,
    'ruc': ?input.ruc,
    'telefono': ?input.telefono,
    'correo_electronico': ?input.correo,
  };

  /// `PUT /restaurantes/{id}`: un opcional vacío se envía `null` para
  /// borrarlo. Nunca incluye estado ni membresía.
  static Map<String, dynamic> update(RestaurantInput input) => {
    'nombre': input.nombre,
    'ruc': input.ruc,
    'telefono': input.telefono,
    'correo_electronico': input.correo,
  };

  /// `POST /sucursales`: latitud y longitud van juntas o ninguna.
  static Map<String, dynamic> branch(BranchInput input) => {
    'restaurante_id': input.restauranteId,
    'nombre': input.nombre,
    'direccion': input.direccion,
    'telefono': ?input.telefono,
    if (input.latitud != null && input.longitud != null) ...{
      'latitud': input.latitud,
      'longitud': input.longitud,
    },
  };

  /// `POST /empleados` con el cargo fijo de administrador de restaurante.
  static Map<String, dynamic> admin(RestaurantAdminInput input) => {
    'identificacion': input.identificacion,
    'nombres': input.nombres,
    'apellidos': input.apellidos,
    'correo_electronico': input.correo,
    'telefono': ?input.telefono,
    'cargo': RestaurantAdminInput.cargo,
    'restaurante_id': input.restauranteId,
    'contrasenia': input.contrasenia,
  };
}
