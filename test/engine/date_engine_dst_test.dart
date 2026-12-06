@Tags(['dst'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid/src/engine/date_engine.dart';

void main() {
  group('DateEngine DST transitions', () {
    test('DST spring-forward (23h) and fall-back (25h) preserve midnight', () {
      // Check if the active OS timezone observes DST in 2026.
      final jan = DateTime(2026, 1, 1);
      final jul = DateTime(2026, 7, 1);
      if (jan.timeZoneOffset == jul.timeZoneOffset) {
        markTestSkipped(
          'Active timezone (${jan.timeZoneName}) does not observe DST; '
          'run with TZ=America/New_York on Linux/macOS.',
        );
        return;
      }

      // Scan 2026 for actual spring-forward (23h) and fall-back (25h) days.
      DateTime? springForward;
      DateTime? fallBack;
      var cursor = DateTime(2026, 1, 1);
      while (cursor.year == 2026) {
        final next = DateEngine.addDays(cursor, 1);
        final hours = next.difference(cursor).inHours;
        if (hours == 23) springForward = cursor;
        if (hours == 25) fallBack = cursor;
        cursor = next;
      }

      expect(springForward, isNotNull);
      expect(fallBack, isNotNull);

      for (final d in [springForward!, fallBack!]) {
        final next = DateEngine.addDays(d, 1);
        final prev = DateEngine.addDays(d, -1);
        expect(next.hour, 0);
        expect(next.minute, 0);
        expect(next.second, 0);
        expect(prev.hour, 0);
        expect(prev.minute, 0);
        expect(prev.second, 0);

        final week = DateEngine.daysInWeek(d);
        expect(week, hasLength(7));
        for (final day in week) {
          expect(day.hour, 0);
          expect(day.minute, 0);
        }

        final range = DateEngine.visibleRange(d, TimeGridView.day);
        expect(range.start, d);
        expect(range.end, next);
      }
    });
  });
}
