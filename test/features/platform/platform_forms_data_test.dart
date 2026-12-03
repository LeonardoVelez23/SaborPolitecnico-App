import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/platform/data/datasources/platform_remote_datasource.dart';
import 'package:sabor_politecnico/features/platform/data/models/platform_bodies.dart';
import 'package:sabor_politecnico/features/platform/data/models/restaurant_admin_model.dart';
import 'package:sabor_politecnico/features/platform/data/repositories/platform_repository_impl.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/platform_form_rules.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

PlatformRepository _repo(StubAdapter adapter) => PlatformRepositoryImpl(
  PlatformRemoteDataSourceImpl(apiClientWith(adapter)),
);

const _restaurantJson = {
  'id': 9,
  'nombre': 'Nuevo',
  'estado': 'activo',
  'ruc': '1790012345001',
};

void main() {
  group('cuerpos según el contrato', () {
    test('POST /restaurantes omite los opcionales vacíos', () {
      expect(PlatformBodies.create(const RestaurantInput(nombre: 'A')), {
        'nombre': 'A',
      });
      expect(
        PlatformBodies.create(
          const RestaurantInput(
            nombre: 'A',
            ruc: '1790012345001',
            telefono: '0999',
            correo: 'a@b.ec',
          ),
        ),
        {
          'nombre': 'A',
          'ruc': '1790012345001',
          'telefono': '0999',
          'correo_electronico': 'a@b.ec',
        },
      );
    });

    test('PUT /restaurantes envía null al vaciar y no toca estado', () {
      final body = PlatformBodies.update(const RestaurantInput(nombre: 'A'));
      expect(body, {
        'nombre': 'A',
        'ruc': null,
        'telefono': null,
        'correo_electronico': null,
      });
      expect(body.containsKey('estado'), isFalse);
      expect(body.containsKey('membresia_vence_en'), isFalse);
    });

    test('POST /sucursales: latitud y longitud van juntas o ninguna', () {
      final withPoint = PlatformBodies.branch(
        const BranchInput(
          restauranteId: 3,
          nombre: 'N',
          direccion: 'D',
          telefono: '1',
          latitud: -0.5,
          longitud: -80.1,
        ),
      );
      expect(withPoint, {
        'restaurante_id': 3,
        'nombre': 'N',
        'direccion': 'D',
        'telefono': '1',
        'latitud': -0.5,
        'longitud': -80.1,
      });
      final without = PlatformBodies.branch(
        const BranchInput(restauranteId: 3, nombre: 'N', direccion: 'D'),
      );
      expect(without.containsKey('latitud'), isFalse);
      expect(without.containsKey('longitud'), isFalse);
      expect(without.containsKey('telefono'), isFalse);
    });

    test('POST /empleados lleva el cargo fijo y el restaurante', () {
      final body = PlatformBodies.admin(
        const RestaurantAdminInput(
          restauranteId: 4,
          identificacion: '1313',
          nombres: 'Ana',
          apellidos: 'Pérez',
          correo: 'ana@x.ec',
          contrasenia: 'Abcdef1!',
        ),
      );
      expect(body['cargo'], 'admin_restaurante');
      expect(body['cargo'], isNot('superadmin'));
      expect(body['restaurante_id'], 4);
      expect(body['correo_electronico'], 'ana@x.ec');
      expect(body.containsKey('sucursal_id'), isFalse);
      expect(body.containsKey('telefono'), isFalse);
    });
  });

  group('repositorio', () {
    test('crear restaurante: POST y lectura del restaurante', () async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {'success': true, 'data': _restaurantJson},
      );
      final result = await _repo(
        adapter,
      ).createRestaurant(const RestaurantInput(nombre: 'Nuevo'));
      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, endsWith('restaurantes'));
      expect((result as Success<Restaurant>).value.id, 9);
    });

    test('editar restaurante: PUT a /restaurantes/{id}', () async {
      final adapter = StubAdapter(
        body: {'success': true, 'data': _restaurantJson},
      );
      await _repo(
        adapter,
      ).updateRestaurant(9, const RestaurantInput(nombre: 'Nuevo'));
      expect(adapter.lastRequest!.method, 'PUT');
      expect(adapter.lastRequest!.path, endsWith('restaurantes/9'));
    });

    test('crear sucursal: POST /sucursales y devuelve la sucursal', () async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {
            'id': 5,
            'restaurante_id': 9,
            'nombre': 'Norte',
            'direccion': 'Calle 1',
            'activa': true,
          },
        },
      );
      final result = await _repo(adapter).createBranch(
        const BranchInput(restauranteId: 9, nombre: 'Norte', direccion: 'C'),
      );
      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, endsWith('sucursales'));
      final branch = (result as Success<PlatformBranch>).value;
      expect(branch.id, 5);
      expect(branch.restauranteId, 9);
    });

    test('crear administrador: POST /empleados', () async {
      final adapter = StubAdapter(
        statusCode: 201,
        body: {
          'success': true,
          'data': {
            'id': 8,
            'nombres': 'Ana',
            'apellidos': 'Pérez',
            'correo_electronico': 'ana@x.ec',
            'cargo': 'admin_restaurante',
            'restaurante_id': 9,
            'sucursal_id': null,
          },
        },
      );
      final result = await _repo(adapter).createAdmin(
        const RestaurantAdminInput(
          restauranteId: 9,
          identificacion: '1',
          nombres: 'Ana',
          apellidos: 'Pérez',
          correo: 'ana@x.ec',
          contrasenia: 'Abcdef1!',
        ),
      );
      expect(adapter.lastRequest!.path, endsWith('empleados'));
      expect(adapter.lastRequest!.data['cargo'], 'admin_restaurante');
      expect((result as Success<RestaurantAdmin>).value.fullName, 'Ana Pérez');
    });

    test('administradores: solo admin_restaurante de ese restaurante', () {
      final admins = RestaurantAdminModel.listFromJson([
        {
          'id': 1,
          'nombres': 'A',
          'apellidos': 'B',
          'correo_electronico': 'a@b.ec',
          'cargo': 'admin_restaurante',
          'restaurante_id': 9,
        },
        {'id': 2, 'cargo': 'admin_restaurante', 'restaurante_id': 10},
        {'id': 3, 'cargo': 'cajero', 'restaurante_id': 9, 'sucursal_id': 4},
        {'id': 4, 'cargo': 'admin', 'restaurante_id': 9, 'sucursal_id': 4},
        {'id': 5, 'cargo': 'superadmin', 'restaurante_id': null},
      ], restaurantId: 9);
      expect(admins.map((a) => a.id), [1]);
    });

    for (final status in [400, 403, 409]) {
      test('error $status del servidor llega con su mensaje', () async {
        final adapter = StubAdapter(
          statusCode: status,
          body: {'success': false, 'message': 'Ya existe un restaurante'},
        );
        final result = await _repo(
          adapter,
        ).createRestaurant(const RestaurantInput(nombre: 'X'));
        final failure = (result as Failed<Restaurant>).failure;
        expect(failure, isA<ServerFailure>());
        expect(failure.message, 'Ya existe un restaurante');
      });
    }
  });

  group('reglas de los formularios', () {
    test('restaurante: nombre obligatorio, RUC 13 dígitos, largos', () {
      expect(
        PlatformFormRules.restaurantName(' '),
        MessageCode.enterRestaurantName,
      );
      expect(
        PlatformFormRules.restaurantName('A' * 151),
        MessageCode.fieldTooLong,
      );
      expect(PlatformFormRules.restaurantName('A' * 150), isNull);
      expect(PlatformFormRules.ruc(''), isNull);
      expect(PlatformFormRules.ruc('1790012345001'), isNull);
      expect(PlatformFormRules.ruc('12345'), MessageCode.invalidRuc);
      expect(PlatformFormRules.ruc('17900123450a1'), MessageCode.invalidRuc);
      expect(PlatformFormRules.phone('1' * 21), MessageCode.fieldTooLong);
      expect(PlatformFormRules.optionalEmail(''), isNull);
      expect(PlatformFormRules.optionalEmail('a@b.ec'), isNull);
      expect(PlatformFormRules.optionalEmail('a@b'), MessageCode.invalidEmail);
    });

    test('sucursal: nombre y dirección obligatorios', () {
      expect(PlatformFormRules.branchName(''), MessageCode.enterBranchName);
      expect(PlatformFormRules.address(' '), MessageCode.enterAddress);
      expect(PlatformFormRules.address('A' * 256), MessageCode.fieldTooLong);
    });

    test('coordenadas: rango, formato y las dos juntas', () {
      expect(PlatformFormRules.latitude(''), isNull);
      expect(PlatformFormRules.latitude('-0,8'), isNull);
      expect(PlatformFormRules.latitude('91'), MessageCode.invalidLatitude);
      expect(PlatformFormRules.latitude('abc'), MessageCode.invalidLatitude);
      expect(PlatformFormRules.longitude('-180'), isNull);
      expect(PlatformFormRules.longitude('181'), MessageCode.invalidLongitude);
      expect(PlatformFormRules.parseCoordinate('-80,1'), -80.1);
      expect(PlatformFormRules.pair('', ''), isNull);
      expect(PlatformFormRules.pair('1', '2'), isNull);
      expect(PlatformFormRules.pair('1', ''), MessageCode.coordinatesTogether);
    });

    test('administrador: obligatorios y correo', () {
      expect(
        PlatformFormRules.identification(''),
        MessageCode.enterAdminIdentification,
      );
      expect(PlatformFormRules.firstNames(' '), MessageCode.enterAdminNames);
      expect(PlatformFormRules.surnames(''), MessageCode.enterAdminSurnames);
      expect(PlatformFormRules.requiredEmail(''), MessageCode.enterAdminEmail);
      expect(PlatformFormRules.requiredEmail('x'), MessageCode.invalidEmail);
      expect(PlatformFormRules.requiredEmail('a@b.ec'), isNull);
    });
  });

  test('DioException sin red llega como NetworkFailure', () async {
    final adapter = StubAdapter(
      error: DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );
    final result = await _repo(adapter).createBranch(
      const BranchInput(restauranteId: 1, nombre: 'a', direccion: 'b'),
    );
    expect((result as Failed<PlatformBranch>).failure, isA<NetworkFailure>());
  });
}
