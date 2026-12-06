import 'dart:math' as math;

import '../engine/date_engine.dart';
import '../models/time_grid_event.dart';

/// Pure-Dart snapping, clamping, and range math for drag and resize gestures.
class TimelineSnapMath {
  const TimelineSnapMath._();

  /// Returns whether [event] is eligible for drag or resize.
  ///
  /// All-day events and multi-day / cross-midnight events are tap-only.
  static bool isInteractiveTimedEvent(TimeGridEvent event) {
    if (event.isAllDay) return false;
    final nextMidnight = DateEngine.addDays(
      DateEngine.startOfDay(event.start),
      1,
    );
    return !event.end.isAfter(nextMidnight);
  }

  /// Snaps [minutes] to the nearest multiple of [snapMinutes].
  static int snapToInterval(double minutes, int snapMinutes) {
    final step = math.max(1, snapMinutes);
    return (minutes / step).round() * step;
  }

  /// Computes the snapped and clamped `(start, end)` for moving [event]
  /// onto [targetDay] with a vertical shift of [deltaMinutes].
  static ({DateTime start, DateTime end}) computeMovedRange({
    required TimeGridEvent event,
    required DateTime targetDay,
    required double deltaMinutes,
    required int snapMinutes,
    required int startHour,
    required int endHour,
  }) {
    final normalizedDay = DateEngine.startOfDay(targetDay);
    final origStartMin = event.start.hour * 60 + event.start.minute;
    final durationMin = event.duration.inMinutes;

    final snappedStart = snapToInterval(
      origStartMin + deltaMinutes,
      snapMinutes,
    );
    final minStart = startHour * 60;
    final maxStart = math.max(minStart, endHour * 60 - durationMin);
    final clampedStart = snappedStart.clamp(minStart, maxStart);

    final newStart = normalizedDay.add(Duration(minutes: clampedStart));
    final newEnd = newStart.add(Duration(minutes: durationMin));
    return (start: newStart, end: newEnd);
  }

  /// Computes the snapped and clamped `(start, end)` for resizing either the
  /// top edge ([isTopEdge] == `true`) or bottom edge of [event].
  static ({DateTime start, DateTime end}) computeResizedRange({
    required TimeGridEvent event,
    required bool isTopEdge,
    required double deltaMinutes,
    required int snapMinutes,
    required int minDurationMinutes,
    required int startHour,
    required int endHour,
  }) {
    final day = DateEngine.startOfDay(event.start);
    final origStartMin = event.start.hour * 60 + event.start.minute;
    final origEndMin = _endMinutesInDay(day, event.end);
    final minDur = math.max(1, minDurationMinutes);

    if (isTopEdge) {
      final snappedStart = snapToInterval(
        origStartMin + deltaMinutes,
        snapMinutes,
      );
      final minAllowed = startHour * 60;
      final maxAllowed = math.max(minAllowed, origEndMin - minDur);
      final clampedStart = snappedStart.clamp(minAllowed, maxAllowed);
      return (start: day.add(Duration(minutes: clampedStart)), end: event.end);
    } else {
      final snappedEnd = snapToInterval(origEndMin + deltaMinutes, snapMinutes);
      final minAllowed = origStartMin + minDur;
      final maxAllowed = math.max(minAllowed, endHour * 60);
      final clampedEnd = snappedEnd.clamp(minAllowed, maxAllowed);
      return (start: event.start, end: day.add(Duration(minutes: clampedEnd)));
    }
  }

  static int _endMinutesInDay(DateTime day, DateTime end) {
    if (!DateEngine.isSameDay(day, end)) {
      return 24 * 60;
    }
    return end.hour * 60 + end.minute;
  }
}
