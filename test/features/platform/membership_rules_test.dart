import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';
import 'package:sabor_politecnico/features/platform/domain/membership_rules.dart';

import '../../helpers/platform_fixtures.dart';

void main() {
  group('ecuadorToday', () {
    test('usa la fecha de Guayaquil (UTC-5)', () {
      expect(ecuadorToday(DateTime.utc(2026, 12, 3, 3)), DateTime(2026, 12, 2));
      expect(ecuadorToday(DateTime.utc(2026, 12, 3, 5)), DateTime(2026, 12, 3));
    });
  });

  group('renewedExpiry', () {
    final today = DateTime(2026, 12, 3);

    test('sin fecha parte de hoy', () {
      expect(renewedExpiry(null, today, 1), DateTime(2027, 1, 3));
    });

    test('vencida parte de hoy', () {
      expect(
        renewedExpiry(DateTime(2026, 10, 1), today, 3),
        DateTime(2027, 3, 3),
      );
    });

    test('vigente suma a su vencimiento', () {
      expect(
        renewedExpiry(DateTime(2026, 12, 20), today, 12),
        DateTime(2027, 12, 20),
      );
    });

    test('el día 31 queda en el último día del mes', () {
      expect(
        renewedExpiry(DateTime(2026, 12, 31), today, 2),
        DateTime(2027, 2, 28),
      );
      expect(
        renewedExpiry(DateTime(2027, 12, 31), DateTime(2027, 12, 1), 2),
        DateTime(2028, 2, 29),
      );
      expect(
        renewedExpiry(DateTime(2026, 1, 31), DateTime(2026, 1, 1), 1),
        DateTime(2026, 2, 28),
      );
    });

    test('cruza el año', () {
      expect(
        renewedExpiry(DateTime(2026, 12, 30), today, 2),
        DateTime(2027, 2, 28),
      );
    });
  });

  test('apiDate da YYYY-MM-DD', () {
    expect(apiDate(DateTime(2027, 3, 5)), '2027-03-05');
  });

  group('lista', () {
    final all = [
      restaurant(
        1,
        nombre: 'Zeta',
        membership: MembershipStatus.alDia,
        dias: 40,
      ),
      restaurant(
        2,
        nombre: 'Álamo',
        membership: MembershipStatus.vencida,
        dias: -2,
        suspendido: true,
      ),
      restaurant(
        3,
        nombre: 'Beta',
        membership: MembershipStatus.porVencer,
        dias: 5,
      ),
      restaurant(
        4,
        nombre: 'Café Ñandú',
        membership: MembershipStatus.sinFecha,
      ),
      restaurant(
        5,
        nombre: 'Delta',
        membership: MembershipStatus.vencida,
        dias: -10,
      ),
      restaurant(
        6,
        nombre: 'Alfa',
        membership: MembershipStatus.porVencer,
        dias: 1,
      ),
    ];

    test(
      'orden: vencidas (más atrasada primero), por vencer, resto por nombre',
      () {
        expect(sortRestaurants(all).map((r) => r.id), [5, 2, 6, 3, 4, 1]);
      },
    );

    test('resumen', () {
      final s = summarize(all);
      expect((s.vencidas, s.porVencer, s.suspendidos), (2, 2, 1));
    });

    test('filtros', () {
      List<int> ids(RestaurantFilter f) =>
          visibleRestaurants(all, filter: f).map((r) => r.id).toList();
      expect(ids(RestaurantFilter.all), hasLength(6));
      expect(ids(RestaurantFilter.vencidas), [5, 2]);
      expect(ids(RestaurantFilter.porVencer), [6, 3]);
      expect(ids(RestaurantFilter.alDia), [1]);
      expect(ids(RestaurantFilter.sinFecha), [4]);
      expect(ids(RestaurantFilter.suspendidos), [2]);
    });

    test('búsqueda sin tildes ni mayúsculas', () {
      expect(visibleRestaurants(all, query: 'alamo').map((r) => r.id), [2]);
      expect(visibleRestaurants(all, query: ' ÑANDU ').map((r) => r.id), [4]);
      expect(
        visibleRestaurants(
          all,
          query: 'a',
          filter: RestaurantFilter.vencidas,
        ).map((r) => r.id),
        [5, 2],
      );
    });
  });
}
