import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/core/utils/result.dart';
import 'package:sabor_politecnico/features/deliveries/domain/entities/delivery_order.dart';
import 'package:sabor_politecnico/features/deliveries/domain/repositories/deliveries_repository.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/complete_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/get_deliveries_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/mark_delivery_on_the_way_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/domain/usecases/take_delivery_usecase.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_state.dart';
import 'package:sabor_politecnico/features/deliveries/presentation/viewmodels/deliveries_viewmodel.dart';

final _now = DateTime(2026, 12, 29, 13);

DeliveryOrder _available({int id = 1}) => DeliveryOrder(
  id: id,
  estado: DeliveryStatus.listo,
  total: 10,
  lines: const [DeliveryLine(nombre: 'Seco de pollo', cantidad: 2)],
  isMine: false,
  distanciaKm: 1.5,
  readySince: _now.subtract(const Duration(minutes: 6)),
);

DeliveryOrder _mine({
  int id = 2,
  DeliveryStatus estado = DeliveryStatus.enCamino,
  bool pagado = false,
  bool bloqueado = false,
}) => DeliveryOrder(
  id: id,
  estado: estado,
  total: 12.5,
  lines: const [DeliveryLine(nombre: 'Encebollado', cantidad: 1)],
  isMine: true,
  pagado: pagado,
  codigoBloqueado: bloqueado,
  cliente: const DeliveryCustomer(nombre: 'Ana Mera', telefono: '0991234567'),
  direccion: const DeliveryDestination(
    alias: 'Casa',
    calle: 'Calle Bolívar 123',
    referencia: 'Portón negro',
    latitud: -0.8462,
    longitud: -80.1652,
  ),
);

class _FakeDeliveriesRepository implements DeliveriesRepository {
  Result<DeliveriesBoard> board = const Success(DeliveriesBoard());
  Result<void> takeResult = const Success(null);
  Result<void> onTheWayResult = const Success(null);
  Result<void> completeResult = const Success(null);
  Completer<Result<void>>? pendingAction;
  Completer<Result<DeliveriesBoard>>? pendingBoard;

  int getCalls = 0;
  final takenIds = <int>[];
  final onTheWayIds = <int>[];
  final completedCalls = <(int, String, bool)>[];

  @override
  Future<Result<DeliveriesBoard>> getDeliveries() async {
    getCalls++;
    if (pendingBoard case final completer?) return completer.future;
    return board;
  }

  @override
  Future<Result<void>> takeDelivery(int orderId) async {
    takenIds.add(orderId);
    if (pendingAction case final completer?) return completer.future;
    return takeResult;
  }

  @override
  Future<Result<void>> markOnTheWay(int orderId) async {
    onTheWayIds.add(orderId);
    if (pendingAction case final completer?) return completer.future;
    return onTheWayResult;
  }

  @override
  Future<Result<void>> completeDelivery(
    int orderId, {
    required String pickupCode,
    required bool cashCollected,
  }) async {
    completedCalls.add((orderId, pickupCode, cashCollected));
    if (pendingAction case final completer?) return completer.future;
    return completeResult;
  }
}

void main() {
  late _FakeDeliveriesRepository repository;
  late DeliveriesViewModel vm;

  setUp(() {
    repository = _FakeDeliveriesRepository();
    vm = DeliveriesViewModel(
      GetDeliveriesUseCase(repository),
      TakeDeliveryUseCase(repository),
      MarkDeliveryOnTheWayUseCase(repository),
      CompleteDeliveryUseCase(repository),
      refreshInterval: Duration.zero,
      now: () => _now,
    );
  });

  tearDown(() => vm.close());

  test(
    'CompleteDeliveryUseCase valida 4 dígitos antes de llamar al repo',
    () async {
      final useCase = CompleteDeliveryUseCase(repository);
      for (final bad in ['', '12', '12345', 'abcd']) {
        final result = await useCase(5, pickupCode: bad, cashCollected: false);
        expect(
          (result as Failed).failure,
          ValidationFailure(MessageCode.pickupCodeRequired),
        );
      }
      expect(repository.completedCalls, isEmpty);

      await useCase(5, pickupCode: ' 4821 ', cashCollected: true);
      expect(repository.completedCalls.single, (5, '4821', true));
    },
  );

  test('primera carga fallida muestra error; recarga sin red conserva lista '
      'con aviso offline', () async {
    repository.board = const Failed(
      NetworkFailure('', code: MessageCode.network),
    );
    await vm.load();
    expect(vm.state.status, DeliveriesStatus.failure);
    expect(vm.state.offline, isTrue);

    repository.board = Success(
      DeliveriesBoard(mias: [_mine()], disponibles: [_available()]),
    );
    await vm.load();
    expect(vm.state.status, DeliveriesStatus.ready);
    expect(vm.state.offline, isFalse);
    expect(vm.state.mias, hasLength(1));
    expect(vm.state.disponibles, hasLength(1));

    // Pierde conexión al recargar: conserva la lista con offline = true.
    repository.board = const Failed(
      NetworkFailure('', code: MessageCode.network),
    );
    await vm.load();
    expect(vm.state.status, DeliveriesStatus.ready);
    expect(vm.state.offline, isTrue);
    expect(vm.state.mias, hasLength(1));
    expect(vm.state.disponibles, hasLength(1));
  });

  test('tomar 409 guarda el mensaje del servidor y recarga la lista', () async {
    repository.board = Success(
      DeliveriesBoard(disponibles: [_available(id: 7)]),
    );
    await vm.load();
    expect(repository.getCalls, 1);

    repository
      ..takeResult = const Failed(
        ServerFailure('Otro repartidor ya tomó este pedido', statusCode: 409),
      )
      ..board = const Success(DeliveriesBoard());

    final ok = await vm.take(7);
    expect(ok, isFalse);
    expect(
      vm.state.actionFailure?.message,
      'Otro repartidor ya tomó este pedido',
    );
    expect(repository.getCalls, 2);
    expect(vm.state.disponibles, isEmpty);
  });

  test('evita el doble toque en tomar, en camino y entregar', () async {
    final order = _mine(id: 8);
    repository
      ..board = Success(
        DeliveriesBoard(mias: [order], disponibles: [_available(id: 7)]),
      )
      ..pendingAction = Completer<Result<void>>();
    await vm.load();

    final firstTake = vm.take(7);
    final secondTake = vm.take(7);
    repository.pendingAction!.complete(const Success(null));
    expect(await firstTake, isTrue);
    expect(await secondTake, isFalse);
    expect(repository.takenIds, [7]);

    repository.pendingAction = Completer<Result<void>>();
    final firstRoute = vm.markOnTheWay(8);
    final secondRoute = vm.markOnTheWay(8);
    repository.pendingAction!.complete(const Success(null));
    expect(await firstRoute, isTrue);
    expect(await secondRoute, isFalse);
    expect(repository.onTheWayIds, [8]);

    repository.pendingAction = Completer<Result<void>>();
    final firstComplete = vm.complete(
      order,
      pickupCode: '4821',
      cashCollected: true,
    );
    final secondComplete = vm.complete(
      order,
      pickupCode: '4821',
      cashCollected: true,
    );
    repository.pendingAction!.complete(const Success(null));
    expect((await firstComplete).outcome, DeliverOutcome.delivered);
    expect((await secondComplete).outcome, DeliverOutcome.busy);
    expect(repository.completedCalls, hasLength(1));
  });

  test(
    'entregar exitoso quita dirección y teléfono del estado de inmediato',
    () async {
      final order = _mine(id: 2);
      repository.board = Success(DeliveriesBoard(mias: [order]));
      await vm.load();

      // Incluso si la recarga posterior falla, el pedido entregado ya salió.
      repository.board = const Failed(
        NetworkFailure('', code: MessageCode.network),
      );
      final attempt = await vm.complete(
        order,
        pickupCode: '4821',
        cashCollected: true,
      );
      expect(attempt.outcome, DeliverOutcome.delivered);
      expect(vm.state.mias, isEmpty);
    },
  );

  test('código incorrecto (400) devuelve wrongCode con el mensaje', () async {
    final order = _mine(id: 2);
    repository
      ..board = Success(DeliveriesBoard(mias: [order]))
      ..completeResult = const Failed(
        ServerFailure('El código de retiro no coincide', statusCode: 400),
      );
    await vm.load();

    final attempt = await vm.complete(
      order,
      pickupCode: '0000',
      cashCollected: true,
    );
    expect(attempt.outcome, DeliverOutcome.wrongCode);
    expect(attempt.failure?.message, 'El código de retiro no coincide');
  });

  test(
    '429 o codigo_bloqueado marcan el pedido bloqueado y recargan',
    () async {
      final order = _mine(id: 2);
      repository.board = Success(DeliveriesBoard(mias: [order]));
      await vm.load();

      for (final failure in const [
        ServerFailure('Demasiados intentos', statusCode: 429),
        ServerFailure(
          'Código bloqueado',
          statusCode: 403,
          apiCode: 'codigo_bloqueado',
        ),
      ]) {
        repository
          ..completeResult = Failed(failure)
          ..board = Success(
            DeliveriesBoard(mias: [_mine(id: 2, bloqueado: true)]),
          );
        final attempt = await vm.complete(
          order,
          pickupCode: '1111',
          cashCollected: true,
        );
        expect(attempt.outcome, DeliverOutcome.blocked);
        expect(vm.state.mias.single.codigoBloqueado, isTrue);
      }
    },
  );

  test('409 ya_pagado recarga y permite reintentar sin cobrar', () async {
    final order = _mine(id: 2, pagado: false);
    repository
      ..board = Success(DeliveriesBoard(mias: [order]))
      ..completeResult = const Failed(
        ServerFailure('Ya pagado', statusCode: 409, apiCode: 'ya_pagado'),
      );
    await vm.load();

    repository.board = Success(
      DeliveriesBoard(mias: [_mine(id: 2, pagado: true)]),
    );
    final attempt = await vm.complete(
      order,
      pickupCode: '4821',
      cashCollected: true,
    );
    expect(attempt.outcome, DeliverOutcome.alreadyPaid);
    expect(vm.state.mias.single.pagado, isTrue);
    expect(repository.getCalls, 2);
  });

  test(
    '409 cobro_requerido recarga y marca que falta cobrar en efectivo',
    () async {
      final order = _mine(id: 2, pagado: true);
      repository
        ..board = Success(DeliveriesBoard(mias: [order]))
        ..completeResult = const Failed(
          ServerFailure(
            'Cobro requerido',
            statusCode: 409,
            apiCode: 'cobro_requerido',
          ),
        );
      await vm.load();

      repository.board = Success(
        DeliveriesBoard(mias: [_mine(id: 2, pagado: false)]),
      );
      final attempt = await vm.complete(
        order,
        pickupCode: '4821',
        cashCollected: false,
      );
      expect(attempt.outcome, DeliverOutcome.cashRequired);
      expect(vm.state.mias.single.pagado, isFalse);
      expect(repository.getCalls, 2);
    },
  );

  test('clear borra todos los pedidos y datos personales del estado', () async {
    repository.board = Success(
      DeliveriesBoard(mias: [_mine()], disponibles: [_available()]),
    );
    await vm.load();
    expect(vm.state.mias, isNotEmpty);

    vm.clear();
    expect(vm.state.mias, isEmpty);
    expect(vm.state.disponibles, isEmpty);
  });

  test(
    'una recarga pedida antes de entregar no devuelve el pedido entregado',
    () async {
      final order = _mine();
      final before = Success(DeliveriesBoard(mias: [order]));
      repository.board = before;
      await vm.load();

      final old = Completer<Result<DeliveriesBoard>>();
      repository.pendingBoard = old;
      final slowLoad = vm.load();
      repository
        ..pendingBoard = null
        ..board = const Success(DeliveriesBoard());
      final attempt = await vm.complete(
        order,
        pickupCode: '4821',
        cashCollected: true,
      );
      expect(attempt.isSuccess, isTrue);

      old.complete(before);
      await slowLoad;
      expect(vm.state.mias, isEmpty);
    },
  );

  test('una recarga en curso al cerrar sesión no vuelve a llenar', () async {
    final old = Completer<Result<DeliveriesBoard>>();
    repository.pendingBoard = old;
    final slowLoad = vm.load();
    vm.clear();
    old.complete(Success(DeliveriesBoard(mias: [_mine()])));
    await slowLoad;
    expect(vm.state.mias, isEmpty);
  });
}
