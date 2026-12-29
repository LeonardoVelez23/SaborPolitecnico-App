import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/router/app_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/session_user.dart';
import 'package:sabor_politecnico/features/staff/domain/entities/staff_role.dart';

void main() {
  group('redirectFor con actualización obligatoria (RF-52)', () {
    test('lleva a actualizar al salir del splash, con o sin sesión', () {
      for (final status in [
        SessionStatus.unauthenticated,
        SessionStatus.authenticated,
        SessionStatus.expired,
      ]) {
        expect(
          redirectFor(status, AppRoutes.menu, updateRequired: true),
          AppRoutes.update,
        );
        expect(
          redirectFor(status, AppRoutes.update, updateRequired: true),
          isNull,
        );
      }
    });

    test('mientras se lee la configuración se queda en el splash', () {
      expect(
        redirectFor(
          SessionStatus.unknown,
          AppRoutes.splash,
          updateRequired: true,
        ),
        isNull,
      );
    });

    test('sin actualización pendiente no se queda en actualizar', () {
      expect(
        redirectFor(SessionStatus.unauthenticated, AppRoutes.update),
        AppRoutes.splash,
      );
    });
  });

  group('redirectFor', () {
    test('sesión desconocida va al splash', () {
      expect(
        redirectFor(SessionStatus.unknown, AppRoutes.menu),
        AppRoutes.splash,
      );
      expect(redirectFor(SessionStatus.unknown, AppRoutes.splash), isNull);
    });

    test('sin sesión solo permite rutas públicas', () {
      expect(
        redirectFor(SessionStatus.unauthenticated, AppRoutes.menu),
        AppRoutes.login,
      );
      expect(
        redirectFor(SessionStatus.unauthenticated, AppRoutes.splash),
        AppRoutes.login,
      );
      expect(
        redirectFor(SessionStatus.unauthenticated, AppRoutes.login),
        isNull,
      );
    });

    test('registro y recuperación son públicos', () {
      for (final ruta in [AppRoutes.register, AppRoutes.recoverPassword]) {
        expect(redirectFor(SessionStatus.unauthenticated, ruta), isNull);
        expect(
          redirectFor(SessionStatus.authenticated, ruta),
          AppRoutes.locations,
        );
      }
    });

    test('los textos legales se abren con o sin sesión', () {
      final ruta = AppRoutes.legalDocument('terminos');
      expect(redirectFor(SessionStatus.unauthenticated, ruta), isNull);
      expect(redirectFor(SessionStatus.authenticated, ruta), isNull);
    });

    test('las pestañas exigen sesión', () {
      for (final ruta in [
        AppRoutes.locations,
        AppRoutes.menu,
        AppRoutes.cart,
        AppRoutes.orders,
        AppRoutes.profile,
        AppRoutes.addresses,
        AppRoutes.addressNew,
        AppRoutes.privacy,
      ]) {
        expect(
          redirectFor(SessionStatus.unauthenticated, ruta),
          AppRoutes.login,
        );
        expect(redirectFor(SessionStatus.authenticated, ruta), isNull);
      }
    });

    test('con sesión saca al usuario del splash y del login hacia Locales', () {
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.login),
        AppRoutes.locations,
      );
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.splash),
        AppRoutes.locations,
      );
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.locations),
        isNull,
      );
      expect(redirectFor(SessionStatus.authenticated, AppRoutes.menu), isNull);
    });

    test('con sesión preserva enlaces profundos de pedidos y pago', () {
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.orderDetail(42)),
        isNull,
      );
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.paymentResult(42)),
        isNull,
      );
    });
  });

  test('con la sesión vencida solo se ven el login y las rutas públicas', () {
    expect(redirectFor(SessionStatus.expired, AppRoutes.menu), AppRoutes.login);
    expect(redirectFor(SessionStatus.expired, AppRoutes.login), isNull);
  });

  group('personal en la app (RF-54, CA-55)', () {
    const auth = SessionStatus.authenticated;
    SessionUser user(String rol) =>
        SessionUser(id: 1, rol: rol, nombre: 'Luis Pérez', sucursalId: 1);
    final mesas = AppRoutes.staffTab(StaffTab.mesas);
    final cocina = AppRoutes.staffTab(StaffTab.cocina);
    final pedidos = AppRoutes.staffTab(StaffTab.pedidos);

    test('al entrar, cada rol va a su inicio', () {
      expect(redirectFor(auth, AppRoutes.login, user: user('mesero')), mesas);
      expect(
        redirectFor(auth, AppRoutes.splash, user: user('cocinero')),
        cocina,
      );
      for (final rol in ['admin', 'cajero', 'empleado']) {
        expect(redirectFor(auth, AppRoutes.login, user: user(rol)), pedidos);
      }
    });

    test('el superadmin entra a Restaurantes; los demás cargos no', () {
      const superadmin = SessionUser(
        id: 1,
        rol: 'admin',
        nombre: 'Dueña',
        cargo: 'superadmin',
      );
      final restaurantes = AppRoutes.staffTab(StaffTab.restaurantes);
      expect(
        redirectFor(auth, AppRoutes.login, user: superadmin),
        restaurantes,
      );
      expect(redirectFor(auth, restaurantes, user: superadmin), isNull);
      expect(
        redirectFor(auth, AppRoutes.staffRestaurant(3), user: superadmin),
        isNull,
      );
      expect(redirectFor(auth, pedidos, user: superadmin), restaurantes);
      expect(redirectFor(auth, mesas, user: superadmin), restaurantes);
      expect(redirectFor(auth, AppRoutes.menu, user: superadmin), restaurantes);
      for (final rol in ['admin', 'cajero', 'mesero', 'cocinero', 'empleado']) {
        expect(
          redirectFor(auth, restaurantes, user: user(rol)),
          AppRoutes.staffTab(StaffRole.fromApi(rol)!.home),
        );
        expect(
          redirectFor(auth, AppRoutes.staffRestaurant(3), user: user(rol)),
          AppRoutes.staffTab(StaffRole.fromApi(rol)!.home),
        );
      }
    });

    test('el admin de restaurante conserva las pestañas del admin', () {
      const adminRestaurante = SessionUser(
        id: 1,
        rol: 'admin',
        nombre: 'Ana',
        cargo: 'admin_restaurante',
      );
      expect(
        redirectFor(auth, AppRoutes.login, user: adminRestaurante),
        pedidos,
      );
      expect(
        redirectFor(
          auth,
          AppRoutes.staffTab(StaffTab.restaurantes),
          user: adminRestaurante,
        ),
        pedidos,
      );
    });

    test('el personal no entra a las pantallas del cliente', () {
      for (final ruta in [
        AppRoutes.locations,
        AppRoutes.menu,
        AppRoutes.cart,
        AppRoutes.profile,
      ]) {
        expect(redirectFor(auth, ruta, user: user('mesero')), mesas);
      }
    });

    test('cada rol solo entra a sus pestañas', () {
      expect(redirectFor(auth, pedidos, user: user('mesero')), mesas);
      expect(
        redirectFor(auth, AppRoutes.staffTableRound(4), user: user('mesero')),
        isNull,
      );
      expect(redirectFor(auth, mesas, user: user('cocinero')), cocina);
      expect(redirectFor(auth, mesas, user: user('cajero')), isNull);
      expect(
        redirectFor(auth, '/personal/otra', user: user('cajero')),
        pedidos,
      );
    });

    test('el cliente no entra a las rutas del personal', () {
      expect(
        redirectFor(auth, mesas, user: user('cliente')),
        AppRoutes.locations,
      );
      expect(redirectFor(auth, cocina), AppRoutes.locations);
      expect(
        redirectFor(auth, AppRoutes.locations, user: user('cliente')),
        isNull,
      );
      expect(redirectFor(auth, AppRoutes.menu, user: user('cliente')), isNull);
    });

    test('los textos legales siguen abiertos para el personal', () {
      expect(
        redirectFor(
          auth,
          AppRoutes.legalDocument('privacidad'),
          user: user('mesero'),
        ),
        isNull,
      );
    });

    test('el repartidor solo entra a Entregas y Perfil; los demás no entran '
        'a Entregas (M14)', () {
      final entregas = AppRoutes.staffTab(StaffTab.entregas);
      final perfil = AppRoutes.staffTab(StaffTab.perfil);
      final repartidor = user('repartidor');
      const repartidorPorCargo = SessionUser(
        id: 2,
        rol: 'empleado',
        cargo: 'repartidor',
        nombre: 'Carlos',
        sucursalId: 1,
      );

      expect(redirectFor(auth, AppRoutes.login, user: repartidor), entregas);
      expect(redirectFor(auth, AppRoutes.splash, user: repartidor), entregas);
      expect(
        redirectFor(auth, AppRoutes.login, user: repartidorPorCargo),
        entregas,
      );
      expect(redirectFor(auth, entregas, user: repartidor), isNull);
      expect(redirectFor(auth, perfil, user: repartidor), isNull);
      expect(
        redirectFor(
          auth,
          AppRoutes.legalDocument('terminos'),
          user: repartidor,
        ),
        isNull,
      );

      for (final forbidden in [
        pedidos,
        cocina,
        mesas,
        AppRoutes.staffTab(StaffTab.listos),
        AppRoutes.staffTab(StaffTab.productos),
        AppRoutes.staffTab(StaffTab.restaurantes),
        AppRoutes.locations,
        AppRoutes.menu,
        AppRoutes.cart,
        AppRoutes.orders,
        AppRoutes.profile,
      ]) {
        expect(
          redirectFor(auth, forbidden, user: repartidor),
          entregas,
          reason: forbidden,
        );
      }

      for (final rol in ['admin', 'cajero', 'mesero', 'cocinero', 'empleado']) {
        expect(
          redirectFor(auth, entregas, user: user(rol)),
          AppRoutes.staffTab(StaffRole.fromApi(rol)!.home),
          reason: rol,
        );
      }
      expect(
        redirectFor(
          auth,
          entregas,
          user: const SessionUser(
            id: 1,
            rol: 'admin',
            nombre: 'Dueña',
            cargo: 'superadmin',
          ),
        ),
        AppRoutes.staffTab(StaffTab.restaurantes),
      );
      expect(
        redirectFor(auth, entregas, user: user('cliente')),
        AppRoutes.locations,
      );
    });
  });
}
