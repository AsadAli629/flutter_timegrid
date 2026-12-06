import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid/src/engine/date_engine.dart';
import 'package:flutter_timegrid/src/engine/event_filter_engine.dart';

void main() {
  group('EventFilterEngine', () {
    final day1 = DateTime(2026, 12, 6);
    final day2 = DateTime(2026, 12, 7);

    final timedMorning = TimeGridEvent(
      id: 't1',
      title: 'Morning',
      start: DateTime(2026, 12, 6, 9, 0),
      end: DateTime(2026, 12, 6, 10, 0),
    );
    final crossMidnight = TimeGridEvent(
      id: 't2',
      title: 'Overnight',
      start: DateTime(2026, 12, 6, 22, 0),
      end: DateTime(2026, 12, 7, 2, 0),
    );
    final allDayMulti = TimeGridEvent(
      id: 'a1',
      title: 'Conference',
      start: DateTime(2026, 12, 6),
      end: DateTime(2026, 12, 8),
      isAllDay: true,
    );

    final events = [timedMorning, crossMidnight, allDayMulti];

    test('filters timed and all-day events per day', () {
      expect(
        EventFilterEngine.timedEventsForDay(events, day1).map((e) => e.id),
        ['t1', 't2'],
      );
      expect(
        EventFilterEngine.timedEventsForDay(events, day2).map((e) => e.id),
        ['t2'],
      );
      expect(
        EventFilterEngine.allDayEventsForDay(events, day1).map((e) => e.id),
        ['a1'],
      );
      expect(
        EventFilterEngine.allDayEventsForDay(events, day2).map((e) => e.id),
        ['a1'],
      );
    });

    test('splits cross-midnight event into per-day segments', () {
      final segments = EventFilterEngine.splitIntoDaySegments(
        crossMidnight,
        DateTime(2026, 12, 6),
        DateTime(2026, 12, 8),
      );

      expect(segments, hasLength(2));
      expect(segments[0].day, day1);
      expect(segments[0].start, DateTime(2026, 12, 6, 22, 0));
      expect(segments[0].end, DateTime(2026, 12, 7, 0, 0));
      expect(segments[0].isFirstSegment, isTrue);
      expect(segments[0].isLastSegment, isFalse);

      expect(segments[1].day, day2);
      expect(segments[1].start, DateTime(2026, 12, 7, 0, 0));
      expect(segments[1].end, DateTime(2026, 12, 7, 2, 0));
      expect(segments[1].isFirstSegment, isFalse);
      expect(segments[1].isLastSegment, isTrue);
    });

    test('groups events by day for month grid', () {
      final grid = DateEngine.monthGridDays(day1);
      final map = EventFilterEngine.eventsByDayForMonth(events, grid);

      expect(map[day1]!.map((e) => e.id), ['t1', 't2', 'a1']);
      expect(map[day2]!.map((e) => e.id), ['t2', 'a1']);
      expect(map[DateTime(2026, 12, 8)], isEmpty);
    });
  });
}
