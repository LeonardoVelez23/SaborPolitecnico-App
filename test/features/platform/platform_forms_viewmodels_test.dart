import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/errors/failures.dart';
import 'package:sabor_politecnico/core/errors/message_code.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/platform_inputs.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_branch_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_admin_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/create_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_admins_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_branches_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/get_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/reactivate_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/renew_membership_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/set_membership_expiry_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/suspend_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/domain/usecases/update_restaurant_usecase.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/admin_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/branch_form_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_state.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_detail_viewmodel.dart';
import 'package:sabor_politecnico/features/platform/presentation/viewmodels/restaurant_form_viewmodel.dart';

import '../../helpers/platform_fixtures.dart';

void main() {
  late FakePlatformRepository repo;
  setUp(() => repo = FakePlatformRepository());

  group('RestaurantFormViewModel', () {
    RestaurantFormViewModel create() => RestaurantFormViewModel(
      CreateRestaurantUseCase(repo),
      UpdateRestaurantUseCase(repo),
    );

    test('sin nombre y con RUC corto no llama al servidor', () async {
      final vm = create();
      final ok = await vm.submit(name: ' ', ruc: '123', phone: '', email: 'x');
      expect(ok, isFalse);
      expect(vm.state.errors, {
        RestaurantField.name: MessageCode.enterRestaurantName,
        RestaurantField.ruc: MessageCode.invalidRuc,
        RestaurantField.email: MessageCode.invalidEmail,
      });
      expect(repo.calls, isEmpty);
      await vm.close();
    });

    test('crear: normaliza y devuelve el restaurante', () async {
      final vm = create();
      final ok = await vm.submit(
        name: '  Café Sol ',
        ruc: ' ',
        phone: '0999',
        email: 'Info@Cafe.EC ',
      );
      expect(ok, isTrue);
      expect(repo.calls, ['createRestaurant']);
      expect(
        repo.inputs.single,
        const RestaurantInput(
          nombre: 'Café Sol',
          telefono: '0999',
          correo: 'info@cafe.ec',
        ),
      );
      expect(vm.state.saved?.nombre, 'Café Sol');
      expect(vm.state.busy, isFalse);
      await vm.close();
    });

    test('editar usa PUT del restaurante indicado', () async {
      final vm = RestaurantFormViewModel(
        CreateRestaurantUseCase(repo),
        UpdateRestaurantUseCase(repo),
        editingId: 7,
      );
      expect(vm.isEditing, isTrue);
      await vm.submit(name: 'Otro', ruc: '', phone: '', email: '');
      expect(repo.calls, ['updateRestaurant7']);
      await vm.close();
    });

    test(
      'error 409 del servidor queda visible y se limpia al editar',
      () async {
        repo.failure = const ServerFailure('Ya existe', statusCode: 409);
        final vm = create();
        expect(
          await vm.submit(name: 'A', ruc: '', phone: '', email: ''),
          isFalse,
        );
        expect(vm.state.failure?.message, 'Ya existe');
        expect(vm.state.busy, isFalse);
        vm.edited(RestaurantField.name);
        expect(vm.state.failure, isNull);
        await vm.close();
      },
    );

    test('no reenvía mientras envía', () async {
      final vm = create();
      final first = vm.submit(name: 'A', ruc: '', phone: '', email: '');
      final second = await vm.submit(name: 'A', ruc: '', phone: '', email: '');
      expect(second, isFalse);
      await first;
      expect(repo.calls, ['createRestaurant']);
      await vm.close();
    });
  });

  group('BranchFormViewModel', () {
    BranchFormViewModel create() =>
        BranchFormViewModel(CreateBranchUseCase(repo), restaurantId: 5);

    test(
      'nombre y dirección obligatorios; una sola coordenada falla',
      () async {
        final vm = create();
        await vm.submit(
          name: '',
          address: '',
          phone: '',
          latitude: '-0.8',
          longitude: '',
        );
        expect(
          vm.state.errors.keys,
          containsAll([
            BranchField.name,
            BranchField.address,
            BranchField.longitude,
          ]),
        );
        expect(
          vm.state.errors[BranchField.longitude],
          MessageCode.coordinatesTogether,
        );
        expect(vm.state.errors.containsKey(BranchField.latitude), isFalse);
        await vm.close();
      },
    );

    test('coordenadas fuera de rango', () async {
      final vm = create();
      await vm.submit(
        name: 'N',
        address: 'D',
        phone: '',
        latitude: '95',
        longitude: '-181',
      );
      expect(vm.state.errors, {
        BranchField.latitude: MessageCode.invalidLatitude,
        BranchField.longitude: MessageCode.invalidLongitude,
      });
      await vm.close();
    });

    test('crea con el restaurante y las coordenadas', () async {
      final vm = create();
      expect(
        await vm.submit(
          name: ' Norte ',
          address: 'Calle 1',
          phone: ' ',
          latitude: '-0,846',
          longitude: '-80.165',
        ),
        isTrue,
      );
      expect(
        repo.inputs.single,
        const BranchInput(
          restauranteId: 5,
          nombre: 'Norte',
          direccion: 'Calle 1',
          latitud: -0.846,
          longitud: -80.165,
        ),
      );
      expect(vm.state.saved?.id, 77);
      await vm.close();
    });

    test('sin ubicación se crea sin coordenadas', () async {
      final vm = create();
      await vm.submit(
        name: 'N',
        address: 'D',
        phone: '',
        latitude: '',
        longitude: '',
      );
      final input = repo.inputs.single as BranchInput;
      expect(input.latitud, isNull);
      expect(input.longitud, isNull);
      await vm.close();
    });

    test('error 400 del servidor', () async {
      repo.failure = const ServerFailure(
        'Ya existe una sucursal',
        statusCode: 400,
      );
      final vm = create();
      await vm.submit(
        name: 'N',
        address: 'D',
        phone: '',
        latitude: '',
        longitude: '',
      );
      expect(vm.state.failure?.message, 'Ya existe una sucursal');
      await vm.close();
    });
  });

  group('AdminFormViewModel', () {
    AdminFormViewModel create() =>
        AdminFormViewModel(CreateRestaurantAdminUseCase(repo), restaurantId: 5);

    test('todos los obligatorios y la política de contraseña', () async {
      final vm = create();
      await vm.submit(
        identification: '',
        names: '',
        surnames: '',
        email: 'mal',
        phone: '',
        password: 'abc',
      );
      expect(vm.state.errors, {
        AdminField.identification: MessageCode.enterAdminIdentification,
        AdminField.names: MessageCode.enterAdminNames,
        AdminField.surnames: MessageCode.enterAdminSurnames,
        AdminField.email: MessageCode.invalidEmail,
        AdminField.password: MessageCode.passwordPolicy,
      });
      expect(repo.calls, isEmpty);
      await vm.close();
    });

    test(
      'crea el administrador del restaurante con correo en minúsculas',
      () async {
        final vm = create();
        expect(
          await vm.submit(
            identification: ' 1313 ',
            names: 'Ana',
            surnames: 'Pérez',
            email: 'ANA@X.ec',
            phone: '',
            password: 'Abcdef1!',
          ),
          isTrue,
        );
        final input = repo.inputs.single as RestaurantAdminInput;
        expect(input.restauranteId, 5);
        expect(input.correo, 'ana@x.ec');
        expect(input.identificacion, '1313');
        expect(vm.state.saved?.id, 55);
        await vm.close();
      },
    );

    test('correo duplicado (409) queda visible', () async {
      repo.failure = const ServerFailure(
        'El correo ya existe',
        statusCode: 409,
      );
      final vm = create();
      await vm.submit(
        identification: '1',
        names: 'A',
        surnames: 'B',
        email: 'a@b.ec',
        phone: '',
        password: 'Abcdef1!',
      );
      expect(vm.state.failure?.message, 'El correo ya existe');
      expect(vm.state.saved, isNull);
      await vm.close();
    });
  });

  group('detalle con administradores', () {
    var changed = 0;
    RestaurantDetailViewModel build() => RestaurantDetailViewModel(
      GetRestaurantUseCase(repo),
      GetRestaurantBranchesUseCase(repo),
      RenewMembershipUseCase(repo),
      SetMembershipExpiryUseCase(repo),
      SuspendRestaurantUseCase(repo),
      ReactivateRestaurantUseCase(repo),
      GetRestaurantAdminsUseCase(repo),
      restaurantId: 1,
      onChanged: () => changed++,
    );
    setUp(() {
      changed = 0;
      repo.restaurants = [restaurant(1)];
      repo.admins = const [
        RestaurantAdmin(
          id: 1,
          restauranteId: 1,
          nombres: 'Ana',
          apellidos: 'Pérez',
          correo: 'a@b.ec',
        ),
        RestaurantAdmin(
          id: 2,
          restauranteId: 2,
          nombres: 'Otro',
          apellidos: 'X',
          correo: 'o@b.ec',
        ),
      ];
    });

    test('lista los administradores del restaurante', () async {
      final vm = build();
      await vm.load();
      expect(vm.state.admins.map((a) => a.id), [1]);
      expect(vm.state.adminsFailed, isFalse);
      await vm.close();
    });

    test('si no se pueden leer, el resto del detalle sigue', () async {
      repo.adminsFailure = const ServerFailure('403', statusCode: 403);
      final vm = build();
      await vm.load();
      expect(vm.state.status, RestaurantDetailStatus.ready);
      expect(vm.state.adminsFailed, isTrue);
      await vm.close();
    });

    test('changed() avisa a la lista y recarga', () async {
      final vm = build();
      await vm.load();
      repo.calls.clear();
      await vm.changed();
      expect(changed, 1);
      expect(repo.calls, contains('get1'));
      await vm.close();
    });
  });
}
