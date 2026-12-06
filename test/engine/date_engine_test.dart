import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid/src/engine/date_engine.dart';

void main() {
  group('DateEngine', () {
    test('leap year and daysInMonth', () {
      expect(DateEngine.isLeapYear(2024), isTrue);
      expect(DateEngine.isLeapYear(2026), isFalse);
      expect(DateEngine.isLeapYear(2000), isTrue);
      expect(DateEngine.isLeapYear(1900), isFalse);

      expect(DateEngine.daysInMonth(2024, DateTime.february), 29);
      expect(DateEngine.daysInMonth(2026, DateTime.february), 28);
      expect(DateEngine.daysInMonth(2026, DateTime.december), 31);
    });

    test('addDays and addMonths handle rollovers and clamping', () {
      expect(
        DateEngine.addDays(DateTime(2026, 12, 31, 15, 30), 1),
        DateTime(2027, 1, 1),
      );
      expect(
        DateEngine.addMonths(DateTime(2026, 1, 31), 1),
        DateTime(2026, 2, 28),
      );
      expect(
        DateEngine.addMonths(DateTime(2024, 1, 31), 1),
        DateTime(2024, 2, 29),
      );
      expect(
        DateEngine.addMonths(DateTime(2026, 1, 15), -1),
        DateTime(2025, 12, 15),
      );
    });

    test('startOfWeek respects configurable firstDayOfWeek', () {
      // 2026-12-06 is a Sunday.
      final sunday = DateTime(2026, 12, 6, 13, 0);

      expect(
        DateEngine.startOfWeek(sunday, firstDayOfWeek: DateTime.monday),
        DateTime(2026, 11, 30),
      );
      expect(
        DateEngine.startOfWeek(sunday, firstDayOfWeek: DateTime.sunday),
        DateTime(2026, 12, 6),
      );
      expect(
        DateEngine.startOfWeek(sunday, firstDayOfWeek: DateTime.saturday),
        DateTime(2026, 12, 5),
      );
    });

    test('monthGridDays produces complete weeks covering the month', () {
      final days = DateEngine.monthGridDays(
        DateTime(2026, 12, 6),
        firstDayOfWeek: DateTime.monday,
      );
      // Dec 1, 2026 is Tuesday -> starts Nov 30 (Mon).
      // Dec 31, 2026 is Thursday -> ends Jan 3 (Sun).
      expect(days.first, DateTime(2026, 11, 30));
      expect(days.last, DateTime(2027, 1, 3));
      expect(days.length % 7, 0);
      expect(days.length, 35);
    });

    test('visibleRange returns expected half-open bounds for all views', () {
      final date = DateTime(2026, 12, 6);

      final dayRange = DateEngine.visibleRange(date, TimeGridView.day);
      expect(dayRange.start, DateTime(2026, 12, 6));
      expect(dayRange.end, DateTime(2026, 12, 7));

      final threeDayRange = DateEngine.visibleRange(
        date,
        TimeGridView.threeDay,
      );
      expect(threeDayRange.start, DateTime(2026, 12, 6));
      expect(threeDayRange.end, DateTime(2026, 12, 9));

      final weekRange = DateEngine.visibleRange(
        date,
        TimeGridView.week,
        firstDayOfWeek: DateTime.monday,
      );
      expect(weekRange.start, DateTime(2026, 11, 30));
      expect(weekRange.end, DateTime(2026, 12, 7));

      final monthRange = DateEngine.visibleRange(
        date,
        TimeGridView.month,
        firstDayOfWeek: DateTime.monday,
      );
      expect(monthRange.start, DateTime(2026, 11, 30));
      expect(monthRange.end, DateTime(2027, 1, 4));
    });
  });
}
