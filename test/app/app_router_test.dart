import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/router/app_router.dart';
import 'package:sabor_politecnico/app/router/app_routes.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';

void main() {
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

    test('con sesión saca al usuario del splash y del login', () {
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.login),
        AppRoutes.menu,
      );
      expect(
        redirectFor(SessionStatus.authenticated, AppRoutes.splash),
        AppRoutes.menu,
      );
      expect(redirectFor(SessionStatus.authenticated, AppRoutes.menu), isNull);
    });
  });
}
