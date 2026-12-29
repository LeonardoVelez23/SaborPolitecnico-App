import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/platform/open_directions.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/data/datasources/deliveries_remote_datasource.dart';
import 'package:sabor_politecnico/features/deliveries/data/models/delivery_order_model.dart';
import 'package:sabor_politecnico/features/deliveries/data/repositories/deliveries_repository_impl.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';

void main() {
  group('DeliveryOrderModel', () {
    test(
      'lee disponibles y mias con sus campos y protege privacidad (RN-93)',
      () {
        final board = DeliveryOrderModel.boardFromJson({
          'disponibles': [
            {
              'id': 41,
              'estado': 'listo',
              'valor_total': '11.50',
              'costo_envio': '1.50',
              'distancia_km': '2.35',
              'pagado': false,
              'listo_en': '2026-12-29T17:10:00.000Z',
              // Incluso si llegaran por error, disponibles nunca guarda PII.
              'direccion_entrega': {
                'alias': 'Casa',
                'calle': 'Av. Principal 123',
              },
              'cliente': {'nombres': 'Ana', 'telefono': '0991234567'},
              'detalles': [
                {
                  'cantidad': 2,
                  'nota': ' sin cebolla ',
                  'producto': {'nombre': 'Seco de pollo'},
                },
              ],
            },
          ],
          'mias': [
            {
              'id': 42,
              'estado': 'en camino',
              'valor_total': 15.0,
              'costo_envio': 2.0,
              'distancia_km': 0.75,
              'pagado': true,
              'codigo_bloqueado': true,
              'en_camino_en': '2026-12-29T17:15:00.000Z',
              'fecha': '2026-12-29',
              'hora': '12:00:00',
              'cliente': {
                'nombres': 'María',
                'apellidos': 'Mera',
                'telefono': '0987654321',
              },
              'direccion_entrega': {
                'alias': 'Oficina',
                'calle': 'Calle Bolívar 456',
                'referencia': 'Edificio azul piso 2',
                'latitud': -0.8462,
                'longitud': -80.1652,
              },
              'detalles': [
                {
                  'cantidad': 1,
                  'producto': {'nombre': 'Ceviche mixto'},
                },
              ],
            },
          ],
        });

        final available = board.disponibles.single;
        expect(available.id, 41);
        expect(available.isMine, isFalse);
        expect(available.estado, DeliveryStatus.listo);
        expect(available.total, 11.5);
        expect(available.costoEnvio, 1.5);
        expect(available.distanciaKm, 2.35);
        expect(available.pagado, isFalse);
        expect(
          available.readySince,
          DateTime.utc(2026, 12, 29, 17, 10).toLocal(),
        );
        expect(available.lines.single.nombre, 'Seco de pollo');
        expect(available.lines.single.nota, 'sin cebolla');
        expect(available.cliente, isNull);
        expect(available.direccion, isNull);

        final mine = board.mias.single;
        expect(mine.id, 42);
        expect(mine.isMine, isTrue);
        expect(mine.estado, DeliveryStatus.enCamino);
        expect(mine.pagado, isTrue);
        expect(mine.codigoBloqueado, isTrue);
        expect(mine.cliente?.nombre, 'María Mera');
        expect(mine.cliente?.telefono, '0987654321');
        expect(mine.direccion?.alias, 'Oficina');
        expect(mine.direccion?.calle, 'Calle Bolívar 456');
        expect(mine.direccion?.referencia, 'Edificio azul piso 2');
        expect(mine.direccion?.latitud, -0.8462);
        expect(mine.direccion?.longitud, -80.1652);

        // toString nunca expone datos personales.
        expect(mine.toString(), isNot(contains('Bolívar')));
        expect(mine.toString(), isNot(contains('0987654321')));
        expect(mine.direccion.toString(), isNot(contains('Bolívar')));
        expect(mine.cliente.toString(), isNot(contains('0987654321')));
      },
    );

    test('estado desconocido no rompe el tablero', () {
      final board = DeliveryOrderModel.boardFromJson({
        'disponibles': const [],
        'mias': [
          {
            'id': 50,
            'estado': 'en_revision',
            'valor_total': 5,
            'detalles': const [],
          },
        ],
      });
      expect(board.mias.single.estado, DeliveryStatus.desconocido);
      expect(board.mias.single.estadoRaw, 'en_revision');
    });
  });

  group('DeliveriesRemoteDataSource y Repository', () {
    test('GET /entregas, POST tomar y POST en-camino', () async {
      final adapter = StubAdapter(
        body: {
          'success': true,
          'data': {'disponibles': const [], 'mias': const []},
        },
      );
      final remote = DeliveriesRemoteDataSourceImpl(apiClientWith(adapter));

      final board = await remote.getDeliveries();
      expect(board.isEmpty, isTrue);
      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, 'entregas');

      await remote.takeDelivery(7);
      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, 'entregas/7/tomar');

      await remote.markOnTheWay(7);
      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, 'entregas/7/en-camino');
    });

    test(
      'POST entregar solo envía cobro_efectivo cuando corresponde',
      () async {
        final adapter = StubAdapter(body: {'success': true, 'data': {}});
        final remote = DeliveriesRemoteDataSourceImpl(apiClientWith(adapter));

        await remote.completeDelivery(
          7,
          pickupCode: '4821',
          cashCollected: true,
        );
        expect(adapter.lastRequest!.method, 'POST');
        expect(adapter.lastRequest!.path, 'entregas/7/entregar');
        expect(jsonDecode(jsonEncode(adapter.lastRequest!.data)), {
          'codigo_retiro': '4821',
          'cobro_efectivo': true,
        });

        await remote.completeDelivery(
          7,
          pickupCode: '4821',
          cashCollected: false,
        );
        expect(jsonDecode(jsonEncode(adapter.lastRequest!.data)), {
          'codigo_retiro': '4821',
        });
      },
    );

    test('el repositorio preserva statusCode y apiCode de 409/429', () async {
      final adapter = StubAdapter(
        statusCode: 409,
        body: {
          'success': false,
          'codigo': 'ya_pagado',
          'message': 'Este pedido ya está pagado',
        },
      );
      final repo = DeliveriesRepositoryImpl(
        DeliveriesRemoteDataSourceImpl(apiClientWith(adapter)),
      );
      final result = await repo.completeDelivery(
        7,
        pickupCode: '4821',
        cashCollected: true,
      );
      final failure = (result as Failed).failure as ServerFailure;
      expect(failure.statusCode, 409);
      expect(failure.apiCode, 'ya_pagado');
      expect(failure.message, 'Este pedido ya está pagado');
    });
  });

  group('openDirections y openPhoneCall compartidos', () {
    test('en Android intenta geo: y cae a Google Maps web si falla', () async {
      final tried = <Uri>[];
      final ok = await openDirections(
        label: 'Casa',
        query: 'Calle Bolívar 456',
        latitude: -0.8462,
        longitude: -80.1652,
        platform: TargetPlatform.android,
        launch: (uri) async {
          tried.add(uri);
          return tried.length == 2;
        },
      );
      expect(ok, isTrue);
      expect(tried, hasLength(2));
      expect(tried.first.scheme, 'geo');
      expect(tried.last.host, 'www.google.com');
    });

    test('openPhoneCall arma tel: limpio y rechaza vacíos', () async {
      Uri? launched;
      expect(
        await openPhoneCall(
          '+593 98-765-4321',
          launch: (uri) async {
            launched = uri;
            return true;
          },
        ),
        isTrue,
      );
      expect(launched, Uri(scheme: 'tel', path: '+593987654321'));
      expect(await openPhoneCall('   '), isFalse);
    });
  });
}
