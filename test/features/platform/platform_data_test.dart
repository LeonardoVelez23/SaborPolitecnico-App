import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/auth/data/models/user_model.dart';
import 'package:sabor_politecnico/features/platform/data/datasources/platform_remote_datasource.dart';
import 'package:sabor_politecnico/features/platform/data/models/restaurant_model.dart';
import 'package:sabor_politecnico/features/platform/data/repositories/platform_repository_impl.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/repositories/platform_repository.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

const _restaurant = {
  'id': 3,
  'nombre': 'Café',
  'ruc': '1790012345001',
  'estado': 'suspendido',
  'motivo_suspension': ' Pago pendiente ',
  'suspendido_en': '2026-12-02T10:00:00.000Z',
  'membresia_vence_en': '2026-12-09',
  'membresia_estado': 'por_vencer',
  'membresia_dias_restantes': 6,
  'sucursales_total': 2,
};

PlatformRepository _repo(StubAdapter adapter) => PlatformRepositoryImpl(
  PlatformRemoteDataSourceImpl(apiClientWith(adapter)),
);

void main() {
  test('RestaurantModel lee la membresía y el estado', () {
    final r = RestaurantModel.fromJson(_restaurant);
    expect(r.suspendido, isTrue);
    expect(r.motivo, 'Pago pendiente');
    expect(r.membership, MembershipStatus.porVencer);
    expect(r.venceEn, DateTime(2026, 12, 9));
    expect(r.diasRestantes, 6);
    expect(r.sucursalesTotal, 2);
    expect(r.ruc, '1790012345001');
  });

  test('sin fecha ni estado de membresía queda Sin fecha', () {
    final r = RestaurantModel.fromJson({
      'id': 1,
      'nombre': 'A',
      'estado': 'activo',
    });
    expect(r.membership, MembershipStatus.sinFecha);
    expect(r.venceEn, isNull);
    expect(r.diasRestantes, isNull);
    expect(r.suspendido, isFalse);
  });

  test('lista y detalle por la API', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': [_restaurant],
      },
    );
    final result = await _repo(adapter).getRestaurants();
    expect((result as Success<List<Restaurant>>).value.single.id, 3);
    expect(adapter.lastRequest!.path, endsWith('restaurantes'));
  });

  test('sucursales: filtra por restaurante_id', () async {
    final adapter = StubAdapter(
      body: {
        'success': true,
        'data': [
          {
            'id': 1,
            'restaurante_id': 3,
            'nombre': 'A',
            'direccion': 'X',
            'activa': true,
          },
          {
            'id': 2,
            'restaurante_id': 4,
            'nombre': 'B',
            'direccion': 'Y',
            'activa': true,
          },
          {
            'id': 3,
            'restaurante_id': 3,
            'nombre': 'C',
            'direccion': 'Z',
            'activa': false,
          },
        ],
      },
    );
    final result = await _repo(adapter).getBranches(3);
    final branches = (result as Success<List<PlatformBranch>>).value;
    expect(branches.map((b) => b.id), [1, 3]);
    expect(branches.last.activa, isFalse);
    expect(adapter.lastRequest!.path, endsWith('sucursales/gestion'));
  });

  test('renovar envía meses al endpoint del contrato', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': _restaurant});
    await _repo(adapter).renew(3, 6);
    expect(adapter.lastRequest!.method, 'POST');
    expect(
      adapter.lastRequest!.path,
      endsWith('restaurantes/3/membresia/renovar'),
    );
    expect(adapter.lastRequest!.data, {'meses': 6});
  });

  test('cambiar vencimiento envía la fecha o null', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': _restaurant});
    final repo = _repo(adapter);
    await repo.setExpiry(3, DateTime(2027, 1, 5));
    // La última petición es la lectura posterior; la del PUT se verifica
    // con el datasource.
    final remote = PlatformRemoteDataSourceImpl(apiClientWith(adapter));
    await remote.setExpiry(3, DateTime(2027, 1, 5));
    expect(adapter.lastRequest!.method, 'PUT');
    expect(adapter.lastRequest!.data, {'membresia_vence_en': '2027-01-05'});
    await remote.setExpiry(3, null);
    expect(adapter.lastRequest!.data, {'membresia_vence_en': null});
  });

  test('suspender y reactivar envían el estado y el motivo', () async {
    final adapter = StubAdapter(body: {'success': true, 'data': _restaurant});
    final remote = PlatformRemoteDataSourceImpl(apiClientWith(adapter));
    await remote.setState(3, suspended: true, reason: 'Membresía vencida');
    expect(adapter.lastRequest!.data, {
      'estado': 'suspendido',
      'motivo_suspension': 'Membresía vencida',
    });
    await remote.setState(3, suspended: true);
    expect(adapter.lastRequest!.data, {'estado': 'suspendido'});
    await remote.setState(3, suspended: false);
    expect(adapter.lastRequest!.data, {'estado': 'activo'});
  });

  test('un 403 llega como fallo con el mensaje del servidor', () async {
    final adapter = StubAdapter(
      statusCode: 403,
      body: {'success': false, 'message': 'Solo el superadmin'},
    );
    final result = await _repo(adapter).renew(3, 1);
    expect(result, isA<Failed<Restaurant>>());
    expect(
      (result as Failed<Restaurant>).failure.message,
      'Solo el superadmin',
    );
  });

  test('UserModel guarda cargo y restaurante del login', () {
    final user = UserModel.fromJson({
      'id': 1,
      'nombres': 'Ana',
      'apellidos': 'Pérez',
      'rol': 'admin',
      'cargo': 'Superadmin',
      'restaurante_id': 5,
    }).toEntity();
    expect(user.cargo, 'superadmin');
    expect(user.restauranteId, 5);
    final session = user.toSessionUser();
    expect(session.cargo, 'superadmin');
    expect(session.restauranteId, 5);
    final client = UserModel.fromJson({'id': 2, 'rol': 'cliente'}).toEntity();
    expect(client.cargo, isNull);
  });
}
