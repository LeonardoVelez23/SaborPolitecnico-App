import 'package:sabor_politecnico/features/platform/domain/entities/restaurant.dart';

/// Filtros de la lista de restaurantes.
enum RestaurantFilter { all, vencidas, porVencer, alDia, sinFecha, suspendidos }

/// Cantidades del resumen de arriba.
class MembershipSummary {
  const MembershipSummary({
    required this.vencidas,
    required this.porVencer,
    required this.suspendidos,
  });

  final int vencidas;
  final int porVencer;
  final int suspendidos;
}

/// Qué pasó con el estado del restaurante tras renovar o cambiar el
/// vencimiento.
enum MembershipChangeOutcome { reactivated, stillSuspended, unchanged }

/// Compara el restaurante [before] y el [after] que devolvió el servidor.
MembershipChangeOutcome membershipChangeOutcome(
  Restaurant before,
  Restaurant after,
) {
  if (!before.suspendido) return MembershipChangeOutcome.unchanged;
  return after.suspendido
      ? MembershipChangeOutcome.stillSuspended
      : MembershipChangeOutcome.reactivated;
}

/// Hoy en America/Guayaquil (UTC-5 todo el año, sin horario de verano),
/// solo fecha.
DateTime ecuadorToday(DateTime now) {
  final local = now.toUtc().subtract(const Duration(hours: 5));
  return DateTime(local.year, local.month, local.day);
}

/// Nueva fecha de vencimiento al renovar [months] meses: parte de la mayor
/// entre [current] y [today] (o [today] si no hay) y suma meses calendario;
/// si el día no existe en el mes destino queda el último día del mes.
DateTime renewedExpiry(DateTime? current, DateTime today, int months) {
  final t = DateTime(today.year, today.month, today.day);
  final c = current == null
      ? t
      : DateTime(current.year, current.month, current.day);
  final base = c.isAfter(t) ? c : t;
  final index = base.year * 12 + (base.month - 1) + months;
  final year = index ~/ 12;
  final month = index % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, base.day > lastDay ? lastDay : base.day);
}

/// Fecha como `YYYY-MM-DD` para la API.
String apiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

MembershipSummary summarize(List<Restaurant> restaurants) => MembershipSummary(
  vencidas: restaurants
      .where((r) => r.membership == MembershipStatus.vencida)
      .length,
  porVencer: restaurants
      .where((r) => r.membership == MembershipStatus.porVencer)
      .length,
  suspendidos: restaurants.where((r) => r.suspendido).length,
);

bool matchesFilter(Restaurant r, RestaurantFilter filter) => switch (filter) {
  RestaurantFilter.all => true,
  RestaurantFilter.vencidas => r.membership == MembershipStatus.vencida,
  RestaurantFilter.porVencer => r.membership == MembershipStatus.porVencer,
  RestaurantFilter.alDia => r.membership == MembershipStatus.alDia,
  RestaurantFilter.sinFecha => r.membership == MembershipStatus.sinFecha,
  RestaurantFilter.suspendidos => r.suspendido,
};

/// Prioridad de orden: vencidas, por vencer y el resto.
int _rank(Restaurant r) => switch (r.membership) {
  MembershipStatus.vencida => 0,
  MembershipStatus.porVencer => 1,
  _ => 2,
};

/// Vencidas primero (la más atrasada arriba), luego por vencer (la más
/// próxima arriba) y el resto por nombre.
List<Restaurant> sortRestaurants(Iterable<Restaurant> restaurants) {
  final list = restaurants.toList();
  list.sort((a, b) {
    final byRank = _rank(a).compareTo(_rank(b));
    if (byRank != 0) return byRank;
    if (_rank(a) < 2) {
      final byDays = (a.diasRestantes ?? 0).compareTo(b.diasRestantes ?? 0);
      if (byDays != 0) return byDays;
    }
    return _fold(a.nombre).compareTo(_fold(b.nombre));
  });
  return list;
}

/// Filtro, búsqueda por nombre (sin tildes ni mayúsculas) y orden.
List<Restaurant> visibleRestaurants(
  List<Restaurant> all, {
  RestaurantFilter filter = RestaurantFilter.all,
  String query = '',
}) {
  final q = _fold(query.trim());
  return sortRestaurants(
    all.where(
      (r) =>
          matchesFilter(r, filter) &&
          (q.isEmpty || _fold(r.nombre).contains(q)),
    ),
  );
}

String _fold(String value) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñ';
  const to = 'aaaaeeeeiiiioooouuuun';
  final lower = value.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}
