import '../models/time_grid_event.dart';
import 'date_engine.dart';

/// A per-day slice of a [TimeGridEvent], used when an event crosses midnight
/// or spans multiple days.
class EventDaySegment {
  /// Creates an [EventDaySegment].
  const EventDaySegment({
    required this.event,
    required this.day,
    required this.start,
    required this.end,
    required this.isFirstSegment,
    required this.isLastSegment,
  });

  /// Original event that this segment belongs to.
  final TimeGridEvent event;

  /// Local-midnight date of this segment.
  final DateTime day;

  /// Clipped start time within [day].
  final DateTime start;

  /// Clipped end time within [day].
  final DateTime end;

  /// Whether this segment contains the original [TimeGridEvent.start].
  final bool isFirstSegment;

  /// Whether this segment contains the original [TimeGridEvent.end].
  final bool isLastSegment;
}

/// Pure-Dart filtering and per-day splitting for [TimeGridEvent] lists.
class EventFilterEngine {
  const EventFilterEngine._();

  /// Returns all events that overlap `[rangeStart, rangeEnd)`.
  static List<TimeGridEvent> eventsForRange(
    List<TimeGridEvent> events,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    return [
      for (final event in events)
        if (event.start.isBefore(rangeEnd) && event.end.isAfter(rangeStart))
          event,
    ];
  }

  /// Returns all events (timed and all-day) overlapping [day].
  static List<TimeGridEvent> eventsForDay(
    List<TimeGridEvent> events,
    DateTime day,
  ) {
    final dayStart = DateEngine.startOfDay(day);
    final dayEnd = DateEngine.addDays(dayStart, 1);
    return eventsForRange(events, dayStart, dayEnd);
  }

  /// Returns timed (`!isAllDay`) events overlapping [day].
  static List<TimeGridEvent> timedEventsForDay(
    List<TimeGridEvent> events,
    DateTime day,
  ) {
    final dayStart = DateEngine.startOfDay(day);
    final dayEnd = DateEngine.addDays(dayStart, 1);
    return [
      for (final event in events)
        if (!event.isAllDay &&
            event.start.isBefore(dayEnd) &&
            event.end.isAfter(dayStart))
          event,
    ];
  }

  /// Returns all-day (`isAllDay`) events overlapping [day].
  static List<TimeGridEvent> allDayEventsForDay(
    List<TimeGridEvent> events,
    DateTime day,
  ) {
    final dayStart = DateEngine.startOfDay(day);
    final dayEnd = DateEngine.addDays(dayStart, 1);
    return [
      for (final event in events)
        if (event.isAllDay &&
            event.start.isBefore(dayEnd) &&
            event.end.isAfter(dayStart))
          event,
    ];
  }

  /// Groups events into a map keyed by each local-midnight date in [gridDays].
  static Map<DateTime, List<TimeGridEvent>> eventsByDayForMonth(
    List<TimeGridEvent> events,
    List<DateTime> gridDays,
  ) {
    final result = <DateTime, List<TimeGridEvent>>{
      for (final day in gridDays) DateEngine.startOfDay(day): <TimeGridEvent>[],
    };
    if (gridDays.isEmpty) return result;

    final rangeStart = DateEngine.startOfDay(gridDays.first);
    final rangeEnd = DateEngine.addDays(
      DateEngine.startOfDay(gridDays.last),
      1,
    );

    for (final event in events) {
      if (!event.start.isBefore(rangeEnd) || !event.end.isAfter(rangeStart)) {
        continue;
      }
      for (final day in result.keys) {
        final dayEnd = DateEngine.addDays(day, 1);
        if (event.start.isBefore(dayEnd) && event.end.isAfter(day)) {
          result[day]!.add(event);
        }
      }
    }
    return result;
  }

  /// Splits [event] into per-day [EventDaySegment]s within `[rangeStart, rangeEnd)`.
  static List<EventDaySegment> splitIntoDaySegments(
    TimeGridEvent event,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    if (!event.start.isBefore(rangeEnd) || !event.end.isAfter(rangeStart)) {
      return const <EventDaySegment>[];
    }

    final firstDay = DateEngine.startOfDay(
      event.start.isAfter(rangeStart) ? event.start : rangeStart,
    );
    final effectiveEnd = event.end.isBefore(rangeEnd) ? event.end : rangeEnd;

    final segments = <EventDaySegment>[];
    var currentDay = firstDay;
    while (currentDay.isBefore(effectiveEnd)) {
      final nextDay = DateEngine.addDays(currentDay, 1);
      final segStart = event.start.isAfter(currentDay)
          ? event.start
          : currentDay;
      final segEnd = event.end.isBefore(nextDay) ? event.end : nextDay;

      if (segEnd.isAfter(segStart)) {
        segments.add(
          EventDaySegment(
            event: event,
            day: currentDay,
            start: segStart,
            end: segEnd,
            isFirstSegment: segStart == event.start,
            isLastSegment: segEnd == event.end,
          ),
        );
      }
      currentDay = nextDay;
    }
    return segments;
  }
}
