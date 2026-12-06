import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid/src/engine/event_layout_engine.dart';

void main() {
  group('EventLayoutEngine', () {
    test('returns empty list for empty input', () {
      expect(EventLayoutEngine.layout(const []), isEmpty);
    });

    test('handles A/B/C overlapping example (09-11, 09:30-10:30, 10-12)', () {
      final day = DateTime(2026, 12, 6);
      final eventA = TimeGridEvent(
        id: 'A',
        title: 'A',
        start: DateTime(2026, 12, 6, 9, 0),
        end: DateTime(2026, 12, 6, 11, 0),
      );
      final eventB = TimeGridEvent(
        id: 'B',
        title: 'B',
        start: DateTime(2026, 12, 6, 9, 30),
        end: DateTime(2026, 12, 6, 10, 30),
      );
      final eventC = TimeGridEvent(
        id: 'C',
        title: 'C',
        start: DateTime(2026, 12, 6, 10, 0),
        end: DateTime(2026, 12, 6, 12, 0),
      );

      final items = EventLayoutEngine.layout([
        eventC,
        eventB,
        eventA,
      ], day: day);
      expect(items, hasLength(3));

      final byId = {for (final item in items) item.event.id: item};
      expect(byId['A']!.columnCount, 3);
      expect(byId['A']!.columnIndex, 0);
      expect(byId['B']!.columnIndex, 1);
      expect(byId['C']!.columnIndex, 2);
      expect(byId['A']!.widthFraction, closeTo(1 / 3, 1e-9));
      expect(byId['B']!.widthFraction, closeTo(1 / 3, 1e-9));
      expect(byId['C']!.widthFraction, closeTo(1 / 3, 1e-9));
      expect(byId['A']!.leftFraction, closeTo(0.0, 1e-9));
      expect(byId['B']!.leftFraction, closeTo(1 / 3, 1e-9));
      expect(byId['C']!.leftFraction, closeTo(2 / 3, 1e-9));
    });

    test('handles nested events', () {
      final day = DateTime(2026, 12, 6);
      final outer = TimeGridEvent(
        id: 'outer',
        title: 'Outer',
        start: DateTime(2026, 12, 6, 8, 0),
        end: DateTime(2026, 12, 6, 10, 0),
      );
      final inner = TimeGridEvent(
        id: 'inner',
        title: 'Inner',
        start: DateTime(2026, 12, 6, 8, 30),
        end: DateTime(2026, 12, 6, 9, 0),
      );

      final items = EventLayoutEngine.layout([outer, inner], day: day);
      final byId = {for (final item in items) item.event.id: item};

      expect(byId['outer']!.columnCount, 2);
      expect(byId['outer']!.columnIndex, 0);
      expect(byId['outer']!.widthFraction, 0.5);
      expect(byId['inner']!.columnCount, 2);
      expect(byId['inner']!.columnIndex, 1);
      expect(byId['inner']!.widthFraction, 0.5);
    });

    test('handles identical events', () {
      final day = DateTime(2026, 12, 6);
      final id1 = TimeGridEvent(
        id: 'id1',
        title: 'Identical 1',
        start: DateTime(2026, 12, 6, 14, 0),
        end: DateTime(2026, 12, 6, 15, 0),
      );
      final id2 = TimeGridEvent(
        id: 'id2',
        title: 'Identical 2',
        start: DateTime(2026, 12, 6, 14, 0),
        end: DateTime(2026, 12, 6, 15, 0),
      );

      final items = EventLayoutEngine.layout([id1, id2], day: day);
      final byId = {for (final item in items) item.event.id: item};

      expect(byId['id1']!.columnCount, 2);
      expect(byId['id1']!.columnIndex, 0);
      expect(byId['id1']!.widthFraction, 0.5);
      expect(byId['id2']!.columnCount, 2);
      expect(byId['id2']!.columnIndex, 1);
      expect(byId['id2']!.widthFraction, 0.5);
    });

    test('handles adjacent events without overlap', () {
      final day = DateTime(2026, 12, 6);
      final adj1 = TimeGridEvent(
        id: 'adj1',
        title: 'Adj 1',
        start: DateTime(2026, 12, 6, 11, 0),
        end: DateTime(2026, 12, 6, 12, 0),
      );
      final adj2 = TimeGridEvent(
        id: 'adj2',
        title: 'Adj 2',
        start: DateTime(2026, 12, 6, 12, 0),
        end: DateTime(2026, 12, 6, 13, 0),
      );

      final items = EventLayoutEngine.layout([adj1, adj2], day: day);
      final byId = {for (final item in items) item.event.id: item};

      expect(byId['adj1']!.columnCount, 1);
      expect(byId['adj1']!.columnIndex, 0);
      expect(byId['adj1']!.widthFraction, 1.0);
      expect(byId['adj2']!.columnCount, 1);
      expect(byId['adj2']!.columnIndex, 0);
      expect(byId['adj2']!.widthFraction, 1.0);
    });

    test('clips cross-midnight events per day', () {
      final day1 = DateTime(2026, 12, 6);
      final day2 = DateTime(2026, 12, 7);
      final night = TimeGridEvent(
        id: 'night',
        title: 'Night',
        start: DateTime(2026, 12, 6, 22, 0),
        end: DateTime(2026, 12, 7, 2, 0),
      );

      final itemsDay1 = EventLayoutEngine.layout([night], day: day1);
      expect(itemsDay1, hasLength(1));
      expect(itemsDay1.first.segmentStart, DateTime(2026, 12, 6, 22, 0));
      expect(itemsDay1.first.segmentEnd, DateTime(2026, 12, 7, 0, 0));

      final itemsDay2 = EventLayoutEngine.layout([night], day: day2);
      expect(itemsDay2, hasLength(1));
      expect(itemsDay2.first.segmentStart, DateTime(2026, 12, 7, 0, 0));
      expect(itemsDay2.first.segmentEnd, DateTime(2026, 12, 7, 2, 0));
    });

    test('lays out 1,000 events in well under 100 ms', () {
      final day = DateTime(2026, 12, 6);
      final events = List<TimeGridEvent>.generate(1000, (i) {
        final startMinute = (i * 7) % (22 * 60);
        final durationMinutes = 30 + (i % 4) * 15;
        final start = DateTime(2026, 12, 6).add(Duration(minutes: startMinute));
        return TimeGridEvent(
          id: 'e-$i',
          title: 'Event $i',
          start: start,
          end: start.add(Duration(minutes: durationMinutes)),
        );
      });

      final sw = Stopwatch()..start();
      final result = EventLayoutEngine.layout(events, day: day);
      sw.stop();

      final maxCols = result.fold<int>(
        0,
        (max, item) => item.columnCount > max ? item.columnCount : max,
      );
      final clusters = result.where((item) => item.columnIndex == 0).length;

      // ignore: avoid_print
      print(
        'EventLayoutEngine 1,000-event spread layout: '
        '${sw.elapsedMicroseconds} us (${sw.elapsedMilliseconds} ms), '
        'maxColumns=$maxCols, columnZeroItems=$clusters',
      );

      expect(result, hasLength(1000));
      expect(sw.elapsedMilliseconds, lessThan(100));
    });

    test(
      'lays out 1,000 heavily overlapping events in a 2-hour window < 100 ms',
      () {
        final day = DateTime(2026, 12, 6);
        final events = List<TimeGridEvent>.generate(1000, (i) {
          final startOffsetMinutes = i % 90;
          final durationMinutes = 30 + (i % 3) * 15;
          final start = DateTime(
            2026,
            12,
            6,
            9,
            0,
          ).add(Duration(minutes: startOffsetMinutes));
          return TimeGridEvent(
            id: 'heavy-$i',
            title: 'Heavy $i',
            start: start,
            end: start.add(Duration(minutes: durationMinutes)),
          );
        });

        final sw = Stopwatch()..start();
        final result = EventLayoutEngine.layout(events, day: day);
        sw.stop();

        final maxCols = result.fold<int>(
          0,
          (max, item) => item.columnCount > max ? item.columnCount : max,
        );

        // ignore: avoid_print
        print(
          'EventLayoutEngine 1,000-event heavy overlap (2h): '
          '${sw.elapsedMicroseconds} us (${sw.elapsedMilliseconds} ms), '
          'maxColumns=$maxCols',
        );

        expect(result, hasLength(1000));
        expect(sw.elapsedMilliseconds, lessThan(100));
      },
    );

    test(
      'lays out 1,000 heavily overlapping events in a 2-hour window < 100 ms',
      () {
        final day = DateTime(2026, 12, 6);
        final events = List<TimeGridEvent>.generate(1000, (i) {
          final startOffsetMinutes = i % 90;
          final durationMinutes = 30 + (i % 3) * 15;
          final start = DateTime(
            2026,
            12,
            6,
            9,
            0,
          ).add(Duration(minutes: startOffsetMinutes));
          return TimeGridEvent(
            id: 'heavy-$i',
            title: 'Heavy $i',
            start: start,
            end: start.add(Duration(minutes: durationMinutes)),
          );
        });

        final sw = Stopwatch()..start();
        final result = EventLayoutEngine.layout(events, day: day);
        sw.stop();

        final maxCols = result.fold<int>(
          0,
          (max, item) => item.columnCount > max ? item.columnCount : max,
        );

        // ignore: avoid_print
        print(
          'EventLayoutEngine 1,000-event heavy overlap (2h): '
          '${sw.elapsedMicroseconds} us (${sw.elapsedMilliseconds} ms), '
          'maxColumns=$maxCols',
        );

        expect(result, hasLength(1000));
        expect(sw.elapsedMilliseconds, lessThan(100));
      },
    );
  });
}
