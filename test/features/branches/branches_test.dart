import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/core/errors/exceptions.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/features/branches/data/datasources/branches_remote_datasource.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_state.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/branch_viewmodel.dart';
import 'package:sabor_politecnico/features/branches/presentation/views/branches_view.dart';

import '../../helpers/api_client_stub.dart';
import '../../helpers/stub_adapter.dart';
import '../../helpers/branch_fixtures.dart';

BranchViewModel _viewModel(FakeBranchesRepository repository) {
  final (load, save) = branchUseCases(repository);
  return BranchViewModel(load, save);
}

void main() {
  group('BranchModel', () {
    test('lee la sucursal con su restaurante y si está abierta', () {
      final branch = BranchModel.fromJson({
        'id': 2,
        'restaurante_id': 1,
        'nombre': 'Norte',
        'direccion': 'Av. Norte',
        'telefono': '0999999999',
        'horario': null,
        'abierta': false,
        'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
      });
      expect(branch, norte);
    });

    test('una respuesta sin restaurante es inválida', () {
      expect(
        () => BranchModel.fromJson({
          'id': 1,
          'nombre': 'X',
          'direccion': 'Y',
          'abierta': true,
        }),
        throwsA(isA<ServerException>()),
      );
    });

    test('el datasource pide /sucursales sin token', () async {
      final adapter = StubAdapter(body: {'success': true, 'data': <Object>[]});
      await BranchesRemoteDataSourceImpl(apiClientWith(adapter)).getBranches();
      expect(adapter.lastRequest!.path, 'sucursales');
      expect(
        adapter.lastRequest!.headers.containsKey('Authorization'),
        isFalse,
      );
    });
  });

  group('BranchViewModel (RF-37)', () {
    blocTest<BranchViewModel, BranchState>(
      'con una sola sucursal la elige sola',
      build: () => _viewModel(FakeBranchesRepository()),
      act: (vm) => vm.load(),
      expect: () => [
        const BranchState(),
        const BranchState(
          status: BranchStatus.ready,
          branches: [principal],
          selected: principal,
        ),
      ],
    );

    blocTest<BranchViewModel, BranchState>(
      'con varias recuerda la última elegida',
      build: () => _viewModel(
        FakeBranchesRepository(branches: [principal, norte], savedId: 2),
      ),
      act: (vm) => vm.load(),
      verify: (vm) => expect(vm.state.selected, norte),
    );

    blocTest<BranchViewModel, BranchState>(
      'con varias y ninguna guardada (o ya no activa) pide elegir',
      build: () => _viewModel(
        FakeBranchesRepository(branches: [principal, norte], savedId: 9),
      ),
      act: (vm) => vm.load(),
      verify: (vm) => expect(vm.state.selected, isNull),
    );

    test(
      'elegir guarda la sucursal; selectById solo acepta las de la lista',
      () async {
        final repository = FakeBranchesRepository(branches: [principal, norte]);
        final vm = _viewModel(repository);
        await vm.load();
        await vm.select(norte);
        expect(repository.savedId, 2);
        expect(await vm.selectById(1), isTrue);
        expect(vm.state.selected, principal);
        expect(await vm.selectById(99), isFalse);
        expect(vm.state.selected, principal);
        await vm.close();
      },
    );

    blocTest<BranchViewModel, BranchState>(
      'sin conexión muestra el error',
      build: () => _viewModel(
        FakeBranchesRepository(failure: const NetworkFailure('Sin conexión')),
      ),
      act: (vm) => vm.load(),
      expect: () => [
        const BranchState(),
        const BranchState(
          status: BranchStatus.failure,
          error: NetworkFailure('Sin conexión'),
        ),
      ],
    );
  });

  testWidgets(
    'BranchesView agrupa por restaurante, marca abierta o cerrada y avisa al elegir',
    (tester) async {
      final vm = _viewModel(
        FakeBranchesRepository(branches: [principal, norte]),
      );
      await vm.load();
      final elegidas = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appLocales,
          home: BlocProvider.value(
            value: vm,
            child: BranchesView(onSelected: (b) => elegidas.add(b.id)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sabor Politécnico'), findsOneWidget);
      expect(find.text('Abierta'), findsOneWidget);
      expect(find.text('Cerrada'), findsOneWidget);
      await tester.tap(find.text('Norte'));
      expect(elegidas, [2]);
      await vm.close();
    },
  );
}
