import '../models/time_grid_event.dart';
import 'date_engine.dart';

/// Positioned layout output for a single event (or per-day segment).
class EventLayoutItem {
  /// Creates an [EventLayoutItem].
  const EventLayoutItem({
    required this.event,
    required this.segmentStart,
    required this.segmentEnd,
    required this.columnIndex,
    required this.columnCount,
    required this.leftFraction,
    required this.widthFraction,
  });

  /// Original event being laid out.
  final TimeGridEvent event;

  /// Effective start time within the laid-out day.
  final DateTime segmentStart;

  /// Effective end time within the laid-out day.
  final DateTime segmentEnd;

  /// Zero-based column index within the connected overlap cluster.
  final int columnIndex;

  /// Total columns in this connected overlap cluster.
  final int columnCount;

  /// Normalized horizontal offset (`columnIndex / columnCount`) in `[0.0, 1.0)`.
  final double leftFraction;

  /// Normalized width (`1.0 / columnCount`) in `(0.0, 1.0]`.
  final double widthFraction;
}

/// Pure-Dart overlapping-event layout engine.
///
/// Groups connected overlapping events into clusters, assigns columns greedily
/// without overlaps, and computes normalized horizontal fractions.
class EventLayoutEngine {
  const EventLayoutEngine._();

  /// Computes overlap layout for [events].
  ///
  /// When [day] is provided, timed events are clipped to `[day, day + 1 day)`
  /// so cross-midnight and multi-day events lay out cleanly per column.
  static List<EventLayoutItem> layout(
    List<TimeGridEvent> events, {
    DateTime? day,
  }) {
    if (events.isEmpty) return const <EventLayoutItem>[];

    final DateTime? dayStart = day != null ? DateEngine.startOfDay(day) : null;
    final DateTime? dayEnd = dayStart != null
        ? DateEngine.addDays(dayStart, 1)
        : null;

    final entries = <_LayoutEntry>[];
    for (final event in events) {
      if (event.isAllDay) continue;
      final DateTime segStart;
      final DateTime segEnd;
      if (dayStart != null && dayEnd != null) {
        if (!event.start.isBefore(dayEnd) || !event.end.isAfter(dayStart)) {
          continue;
        }
        segStart = event.start.isAfter(dayStart) ? event.start : dayStart;
        segEnd = event.end.isBefore(dayEnd) ? event.end : dayEnd;
      } else {
        segStart = event.start;
        segEnd = event.end;
      }
      if (segEnd.isAfter(segStart)) {
        entries.add(_LayoutEntry(event, segStart, segEnd));
      }
    }

    if (entries.isEmpty) return const <EventLayoutItem>[];

    entries.sort((a, b) {
      final startCmp = a.start.compareTo(b.start);
      if (startCmp != 0) return startCmp;
      final endCmp = b.end.compareTo(a.end);
      if (endCmp != 0) return endCmp;
      return a.event.id.compareTo(b.event.id);
    });

    final results = <EventLayoutItem>[];
    var clusterStartIndex = 0;
    var clusterMaxEnd = entries.first.end;

    for (var i = 1; i < entries.length; i++) {
      final current = entries[i];
      if (!current.start.isBefore(clusterMaxEnd)) {
        _assignClusterColumns(entries, clusterStartIndex, i, results);
        clusterStartIndex = i;
        clusterMaxEnd = current.end;
      } else if (current.end.isAfter(clusterMaxEnd)) {
        clusterMaxEnd = current.end;
      }
    }
    _assignClusterColumns(entries, clusterStartIndex, entries.length, results);

    return results;
  }

  static void _assignClusterColumns(
    List<_LayoutEntry> entries,
    int startIndex,
    int endIndex,
    List<EventLayoutItem> output,
  ) {
    final columnEnds = <DateTime>[];
    final assignedColumns = List<int>.filled(endIndex - startIndex, 0);

    for (var i = startIndex; i < endIndex; i++) {
      final entry = entries[i];
      var placedColumn = -1;
      for (var c = 0; c < columnEnds.length; c++) {
        if (!entry.start.isBefore(columnEnds[c])) {
          placedColumn = c;
          columnEnds[c] = entry.end;
          break;
        }
      }
      if (placedColumn == -1) {
        placedColumn = columnEnds.length;
        columnEnds.add(entry.end);
      }
      assignedColumns[i - startIndex] = placedColumn;
    }

    final columnCount = columnEnds.length;
    final widthFraction = 1.0 / columnCount;

    for (var i = startIndex; i < endIndex; i++) {
      final entry = entries[i];
      final col = assignedColumns[i - startIndex];
      output.add(
        EventLayoutItem(
          event: entry.event,
          segmentStart: entry.start,
          segmentEnd: entry.end,
          columnIndex: col,
          columnCount: columnCount,
          leftFraction: col / columnCount,
          widthFraction: widthFraction,
        ),
      );
    }
  }
}

class _LayoutEntry {
  _LayoutEntry(this.event, this.start, this.end);

  final TimeGridEvent event;
  final DateTime start;
  final DateTime end;
}
