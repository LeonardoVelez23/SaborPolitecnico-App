import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/features/branches/data/models/branch_model.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch.dart';
import 'package:sabor_politecnico/features/branches/domain/entities/branch_schedule.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/branch_schedule_status.dart';
import 'package:sabor_politecnico/features/branches/presentation/widgets/location_labels.dart';
import 'package:sabor_politecnico/l10n/app_localizations_en.dart';
import 'package:sabor_politecnico/l10n/app_localizations_es.dart';

void main() {
  final es = AppLocalizationsEs();
  final en = AppLocalizationsEn();

  group('BranchSchedule.fromJson y BranchModel', () {
    test('parsea días con y sin tildes y ordena franjas', () {
      final schedule = BranchSchedule.fromJson({
        'miércoles': [
          ['18:00', '22:00'],
          ['08:00', '14:00'],
        ],
        'sábado': [
          ['09:00', '15:00'],
        ],
        'invalido': [
          ['08:00', '10:00'],
        ],
        'lunes': [
          ['08:00', '08:00'], // duración cero ignorada
          ['99:00', '10:00'], // hora inválida ignorada
        ],
      });

      expect(schedule, isNotNull);
      expect(schedule!.rangesFor(DateTime.wednesday), const [
        ScheduleRange(openMinutes: 8 * 60, closeMinutes: 14 * 60),
        ScheduleRange(openMinutes: 18 * 60, closeMinutes: 22 * 60),
      ]);
      expect(schedule.rangesFor(DateTime.saturday), const [
        ScheduleRange(openMinutes: 9 * 60, closeMinutes: 15 * 60),
      ]);
      expect(schedule.rangesFor(DateTime.monday), isEmpty);
    });

    test('BranchModel lee horario jsonb cuando llega del backend', () {
      final branch = BranchModel.fromJson({
        'id': 5,
        'nombre': 'Centro',
        'direccion': 'Calle Bolívar',
        'abierta': true,
        'horario': {
          'lunes': [
            ['07:00', '22:00'],
          ],
        },
        'restaurante': {'id': 1, 'nombre': 'Sabor Politécnico'},
      });

      expect(branch.horario, isNotNull);
      expect(branch.horario!.rangesFor(DateTime.monday), const [
        ScheduleRange(openMinutes: 7 * 60, closeMinutes: 22 * 60),
      ]);
    });
  });

  group('evaluateBranchSchedule (función pura)', () {
    final standard = BranchSchedule.fromJson({
      'lunes': [
        ['08:00', '14:00'],
        ['18:00', '22:00'],
      ],
      'martes': [
        ['08:00', '22:00'],
      ],
      'viernes': [
        ['09:00', '21:00'],
      ],
    })!;

    test('abierto dentro de la franja indica hora de cierre', () {
      // Lunes 2026-11-30 a las 19:30
      final status = evaluateBranchSchedule(
        standard,
        fallbackOpen: true,
        now: DateTime(2026, 11, 30, 19, 30),
      );
      expect(status.isOpen, isTrue);
      expect(status.kind, BranchScheduleKind.openUntil);
      expect(status.time, '22:00');
      expect(branchScheduleLabel(es, status), 'Abierto · cierra a las 22:00');
      expect(branchScheduleLabel(en, status), 'Open · closes at 22:00');
    });

    test('cerrado con segunda franja hoy indica abre hoy', () {
      // Lunes 2026-11-30 a las 15:00 (entre 14:00 y 18:00)
      final status = evaluateBranchSchedule(
        standard,
        fallbackOpen: false,
        now: DateTime(2026, 11, 30, 15),
      );
      expect(status.isOpen, isFalse);
      expect(status.kind, BranchScheduleKind.opensToday);
      expect(status.time, '18:00');
      expect(
        branchScheduleLabel(es, status),
        'Cerrado · abre hoy a las 18:00',
      );
      expect(
        branchScheduleLabel(en, status),
        'Closed · opens today at 18:00',
      );
    });

    test('cerrado tras cierre de hoy indica abre mañana', () {
      // Lunes 2026-11-30 a las 22:00 (cierre exacto es exclusivo)
      final status = evaluateBranchSchedule(
        standard,
        fallbackOpen: false,
        now: DateTime(2026, 11, 30, 22),
      );
      expect(status.isOpen, isFalse);
      expect(status.kind, BranchScheduleKind.opensTomorrow);
      expect(status.time, '08:00');
      expect(
        branchScheduleLabel(es, status),
        'Cerrado · abre mañana a las 08:00',
      );
      expect(
        branchScheduleLabel(en, status),
        'Closed · opens tomorrow at 08:00',
      );
    });

    test('día sin horario busca el siguiente día con apertura', () {
      // Sábado 2026-12-05 a las 10:00 (sábado y domingo sin horario -> lunes)
      final status = evaluateBranchSchedule(
        standard,
        fallbackOpen: false,
        now: DateTime(2026, 12, 5, 10),
      );
      expect(status.isOpen, isFalse);
      expect(status.kind, BranchScheduleKind.opensOnWeekday);
      expect(status.weekday, DateTime.monday);
      expect(status.time, '08:00');
      expect(
        branchScheduleLabel(es, status),
        'Cerrado · abre el lunes a las 08:00',
      );
      expect(
        branchScheduleLabel(en, status),
        'Closed · opens Monday at 08:00',
      );
    });

    test('domingo sin horario pero lunes abierto indica abre mañana', () {
      // Domingo 2026-12-06 a las 12:00 -> lunes es mañana
      final status = evaluateBranchSchedule(
        standard,
        fallbackOpen: false,
        now: DateTime(2026, 12, 6, 12),
      );
      expect(status.kind, BranchScheduleKind.opensTomorrow);
      expect(status.time, '08:00');
    });

    test('borde de medianoche: cierre a las 00:00 y 24:00', () {
      final midnightClose = BranchSchedule.fromJson({
        'lunes': [
          ['18:00', '00:00'],
        ],
        'martes': [
          ['08:00', '24:00'],
        ],
      })!;

      // Lunes 23:59 -> abierto, cierra a las 00:00
      final beforeMidnight = evaluateBranchSchedule(
        midnightClose,
        fallbackOpen: true,
        now: DateTime(2026, 11, 30, 23, 59),
      );
      expect(beforeMidnight.isOpen, isTrue);
      expect(beforeMidnight.time, '00:00');

      // Martes 00:00 exacto -> ya cerró el lunes, abre hoy martes a las 08:00
      final exactMidnight = evaluateBranchSchedule(
        midnightClose,
        fallbackOpen: false,
        now: DateTime(2026, 12, 1, 0, 0),
      );
      expect(exactMidnight.isOpen, isFalse);
      expect(exactMidnight.kind, BranchScheduleKind.opensToday);
      expect(exactMidnight.time, '08:00');

      // Martes 23:30 con cierre 24:00 -> abierto, cierra a las 00:00
      final lateTuesday = evaluateBranchSchedule(
        midnightClose,
        fallbackOpen: true,
        now: DateTime(2026, 12, 1, 23, 30),
      );
      expect(lateTuesday.isOpen, isTrue);
      expect(lateTuesday.time, '00:00');
    });

    test('horario que cruza la medianoche (20:00–02:00)', () {
      final overnight = BranchSchedule.fromJson({
        'viernes': [
          ['20:00', '02:00'],
        ],
        'sabado': [
          ['12:00', '23:00'],
        ],
      })!;

      // Viernes 2026-12-04 23:30 -> abierto hasta 02:00
      final fridayNight = evaluateBranchSchedule(
        overnight,
        fallbackOpen: true,
        now: DateTime(2026, 12, 4, 23, 30),
      );
      expect(fridayNight.isOpen, isTrue);
      expect(fridayNight.time, '02:00');

      // Sábado 2026-12-05 00:00 (medianoche exacta) -> sigue abierto hasta 02:00
      final saturdayMidnight = evaluateBranchSchedule(
        overnight,
        fallbackOpen: true,
        now: DateTime(2026, 12, 5, 0, 0),
      );
      expect(saturdayMidnight.isOpen, isTrue);
      expect(saturdayMidnight.time, '02:00');

      // Sábado 01:59 -> sigue abierto hasta 02:00
      final saturdayEarly = evaluateBranchSchedule(
        overnight,
        fallbackOpen: true,
        now: DateTime(2026, 12, 5, 1, 59),
      );
      expect(saturdayEarly.isOpen, isTrue);
      expect(saturdayEarly.time, '02:00');

      // Sábado 02:00 exacto -> cerrado, abre hoy a las 12:00
      final afterClose = evaluateBranchSchedule(
        overnight,
        fallbackOpen: false,
        now: DateTime(2026, 12, 5, 2, 0),
      );
      expect(afterClose.isOpen, isFalse);
      expect(afterClose.kind, BranchScheduleKind.opensToday);
      expect(afterClose.time, '12:00');
    });

    test('horario con un solo día a la semana vuelve a abrir en 7 días', () {
      final mondayOnly = BranchSchedule.fromJson({
        'lunes': [
          ['08:00', '12:00'],
        ],
      })!;

      // Lunes 15:00 -> próximo lunes 08:00
      final status = evaluateBranchSchedule(
        mondayOnly,
        fallbackOpen: false,
        now: DateTime(2026, 11, 30, 15),
      );
      expect(status.isOpen, isFalse);
      expect(status.kind, BranchScheduleKind.opensOnWeekday);
      expect(status.weekday, DateTime.monday);
      expect(status.time, '08:00');
    });

    test('horario null usa fallbackOpen y horario vacío devuelve cerrado', () {
      const openBranch = Branch(
        id: 1,
        nombre: 'Centro',
        direccion: 'Calle 1',
        restauranteId: 1,
        restauranteNombre: 'Sabor',
        abierta: true,
      );
      const closedBranch = Branch(
        id: 2,
        nombre: 'Norte',
        direccion: 'Calle 2',
        restauranteId: 1,
        restauranteNombre: 'Sabor',
        abierta: false,
      );

      expect(branchScheduleStatus(openBranch).kind, BranchScheduleKind.open);
      expect(
        branchScheduleLabel(es, branchScheduleStatus(openBranch)),
        'Abierto',
      );
      expect(
        branchScheduleStatus(closedBranch).kind,
        BranchScheduleKind.closed,
      );

      final empty = evaluateBranchSchedule(
        const BranchSchedule({}),
        fallbackOpen: true,
        now: DateTime(2026, 11, 30, 10),
      );
      expect(empty.isOpen, isFalse);
      expect(empty.kind, BranchScheduleKind.closed);
    });
  });
}
