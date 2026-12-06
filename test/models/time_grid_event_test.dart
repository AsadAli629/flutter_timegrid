import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';

void main() {
  group('TimeGridEvent', () {
    test('constructs valid timed event and computes duration', () {
      final event = TimeGridEvent(
        id: '1',
        title: 'Standup',
        start: DateTime(2026, 12, 6, 9, 0),
        end: DateTime(2026, 12, 6, 9, 30),
        color: const Color(0xFF1A73E8),
        location: 'Room A',
        description: 'Daily sync',
        metadata: const {'team': 'core'},
      );

      expect(event.duration, const Duration(minutes: 30));
      expect(event.isAllDay, isFalse);
      expect(event.metadata['team'], 'core');
    });

    test('throws ArgumentError when timed event end <= start', () {
      expect(
        () => TimeGridEvent(
          id: '1',
          title: 'Invalid',
          start: DateTime(2026, 12, 6, 10, 0),
          end: DateTime(2026, 12, 6, 10, 0),
        ),
        throwsArgumentError,
      );

      expect(
        () => TimeGridEvent(
          id: '2',
          title: 'Reversed',
          start: DateTime(2026, 12, 6, 11, 0),
          end: DateTime(2026, 12, 6, 10, 0),
        ),
        throwsArgumentError,
      );
    });

    test('normalizes all-day events to local midnight and validates', () {
      final event = TimeGridEvent(
        id: 'all-day-1',
        title: 'Holiday',
        start: DateTime(2026, 12, 6, 14, 30),
        end: DateTime(2026, 12, 7, 8, 15),
        isAllDay: true,
      );

      expect(event.start, DateTime(2026, 12, 6));
      expect(event.end, DateTime(2026, 12, 7));

      expect(
        () => TimeGridEvent(
          id: 'all-day-bad',
          title: 'Same day',
          start: DateTime(2026, 12, 6, 9, 0),
          end: DateTime(2026, 12, 6, 17, 0),
          isAllDay: true,
        ),
        throwsArgumentError,
      );
    });

    test('metadata map is unmodifiable', () {
      final source = <String, Object?>{'k': 'v'};
      final event = TimeGridEvent(
        id: '1',
        title: 'Immutable',
        start: DateTime(2026, 12, 6, 9, 0),
        end: DateTime(2026, 12, 6, 10, 0),
        metadata: source,
      );

      source['k'] = 'mutated';
      expect(event.metadata['k'], 'v');
      expect(() => event.metadata['x'] = 1, throwsUnsupportedError);
    });

    test('supports copyWith and value equality', () {
      final a = TimeGridEvent(
        id: '1',
        title: 'Meeting',
        start: DateTime(2026, 12, 6, 9, 0),
        end: DateTime(2026, 12, 6, 10, 0),
        metadata: const {'a': 1, 'b': 2},
      );
      final b = a.copyWith();
      final c = a.copyWith(title: 'Updated');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(c.title, 'Updated');
    });
  });
}
