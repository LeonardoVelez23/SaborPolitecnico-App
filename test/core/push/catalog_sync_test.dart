import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/push/catalog_sync.dart';
import 'package:sabor_politecnico/core/push/catalog_topic_preferences.dart';
import 'package:sabor_politecnico/core/push/push_messaging.dart';
import 'package:sabor_politecnico/features/notifications/domain/services/push_notifications.dart';

import '../../helpers/push_fakes.dart';

void main() {
  late FakePushMessaging messaging;
  late CatalogTopicPreferences preferences;
  late CatalogSync sync;

  setUp(() {
    messaging = FakePushMessaging();
    preferences = StoreCatalogTopicPreferences(MemoryKeyValueStore());
    sync = CatalogSync(messaging, preferences);
  });

  group('PushMessage catálogo', () {
    test('NoopPushMessaging reporta plataforma none', () {
      expect(const NoopPushMessaging().platform, 'none');
    });

    test('reconoce {tipo: catalogo, sucursal_id}', () {
      final msg = PushMessage.fromData({
        'tipo': 'catalogo',
        'sucursal_id': '3',
      });
      expect(msg.isCatalog, isTrue);
      expect(msg.branchId, 3);
      expect(msg.orderId, isNull);
    });

    test('un aviso de pedido no se marca como catálogo', () {
      final msg = PushMessage.fromData({'tipo': 'pedido', 'pedido_id': '7'});
      expect(msg.isCatalog, isFalse);
      expect(msg.orderId, 7);
    });
  });

  group('CatalogSync topic sucursal_<id>', () {
    test(
      'al elegir sucursal suscribe sucursal_<id> y recuerda la elección',
      () async {
        await sync.selectBranch(3);

        expect(messaging.subscribedTopics, ['sucursal_3']);
        expect(messaging.unsubscribedTopics, isEmpty);
        expect(await preferences.readCatalogTopicBranchId(), 3);
      },
    );

    test(
      'al cambiar de sucursal da de baja la anterior y suscribe la nueva',
      () async {
        await sync.selectBranch(1);
        await sync.selectBranch(2);
        await sync.selectBranch(2);

        expect(messaging.subscribedTopics, ['sucursal_1', 'sucursal_2']);
        expect(messaging.unsubscribedTopics, ['sucursal_1']);
        expect(messaging.activeTopics, {'sucursal_2'});
      },
    );

    test(
      'tras reiniciar la app da de baja el topic guardado si cambia la sucursal',
      () async {
        await preferences.saveCatalogTopicBranchId(5);
        final restarted = CatalogSync(messaging, preferences);

        await restarted.selectBranch(8);

        expect(messaging.unsubscribedTopics, ['sucursal_5']);
        expect(messaging.subscribedTopics, ['sucursal_8']);
        expect(await preferences.readCatalogTopicBranchId(), 8);
      },
    );

    test('emite solo mensajes tipo catalogo en updates', () async {
      final received = <int>[];
      final sub = sync.updates.listen(received.add);

      messaging.foreground
        ..add(PushMessage.fromData({'tipo': 'pedido', 'pedido_id': '4'}))
        ..add(PushMessage.fromData({'tipo': 'catalogo', 'sucursal_id': '3'}))
        ..add(PushMessage.fromData({'tipo': 'catalogo', 'sucursal_id': '9'}));
      await pumpEventQueue();

      expect(received, [3, 9]);
      await sub.cancel();
    });

    test(
      'PushNotifications no reenvía mensajes de catálogo como avisos visibles',
      () async {
        final push = PushNotifications(
          messaging,
          FakeDevicesRepository(),
          MemoryPushPreferences(),
        );
        final visible = <PushMessage>[];
        final sub = push.foregroundMessages.listen(visible.add);

        messaging.foreground
          ..add(PushMessage.fromData({'tipo': 'catalogo', 'sucursal_id': '3'}))
          ..add(
            PushMessage.fromData({
              'tipo': 'pedido',
              'pedido_id': '12',
            }, body: 'Tu pedido está listo'),
          );
        await pumpEventQueue();

        expect(visible.map((m) => m.orderId), [12]);
        await sub.cancel();
      },
    );
  });
}
