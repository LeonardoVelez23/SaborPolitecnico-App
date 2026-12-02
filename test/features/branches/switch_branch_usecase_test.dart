import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/switch_branch_usecase.dart';

import '../../helpers/branch_fixtures.dart';

void main() {
  const useCase = SwitchBranchUseCase();

  group('SwitchBranchUseCase (RF-39)', () {
    test(
      'misma sucursal: selecciona sin pedir confirmación ni vaciar carrito',
      () async {
        var asked = false;
        var cleared = false;
        Branch? selected;

        expect(
          useCase.requiresConfirmation(target: principal, cartBranchId: 1),
          isFalse,
        );

        final outcome = await useCase(
          target: principal,
          cartBranchId: 1,
          confirmClearCart: () async {
            asked = true;
            return false;
          },
          clearCart: () => cleared = true,
          selectBranch: (b) async => selected = b,
        );

        expect(outcome, SwitchBranchOutcome.switched);
        expect(outcome.changed, isTrue);
        expect(asked, isFalse);
        expect(cleared, isFalse);
        expect(selected, principal);
      },
    );

    test(
      'carrito vacío: selecciona sin pedir confirmación ni vaciar carrito',
      () async {
        var asked = false;
        var cleared = false;
        Branch? selected;

        expect(
          useCase.requiresConfirmation(target: norte, cartBranchId: null),
          isFalse,
        );

        final outcome = await useCase(
          target: norte,
          cartBranchId: null,
          confirmClearCart: () async {
            asked = true;
            return false;
          },
          clearCart: () => cleared = true,
          selectBranch: (b) async => selected = b,
        );

        expect(outcome, SwitchBranchOutcome.switched);
        expect(outcome.changed, isTrue);
        expect(asked, isFalse);
        expect(cleared, isFalse);
        expect(selected, norte);
      },
    );

    test(
      'carrito de otra sucursal y confirma: vacía el carrito y luego selecciona',
      () async {
        final events = <String>[];
        Branch? selected;

        expect(
          useCase.requiresConfirmation(target: norte, cartBranchId: 1),
          isTrue,
        );

        final outcome = await useCase(
          target: norte,
          cartBranchId: 1,
          confirmClearCart: () async {
            events.add('confirm');
            return true;
          },
          clearCart: () => events.add('clear'),
          selectBranch: (b) async {
            events.add('select');
            selected = b;
          },
        );

        expect(outcome, SwitchBranchOutcome.switchedAndClearedCart);
        expect(outcome.changed, isTrue);
        expect(events, ['confirm', 'clear', 'select']);
        expect(selected, norte);
      },
    );

    test(
      'carrito de otra sucursal y cancela: no vacía el carrito ni cambia sucursal',
      () async {
        var asked = false;
        var cleared = false;
        Branch? selected;

        final outcome = await useCase(
          target: norte,
          cartBranchId: 1,
          confirmClearCart: () async {
            asked = true;
            return false;
          },
          clearCart: () => cleared = true,
          selectBranch: (b) async => selected = b,
        );

        expect(outcome, SwitchBranchOutcome.cancelled);
        expect(outcome.changed, isFalse);
        expect(asked, isTrue);
        expect(cleared, isFalse);
        expect(selected, isNull);
      },
    );
  });
}
