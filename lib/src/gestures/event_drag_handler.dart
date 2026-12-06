import '../models/time_grid_event.dart';
import 'timeline_snap_math.dart';

/// State and update handler for dragging an event across time and days.
class EventDragHandler {
  TimeGridEvent? _activeEvent;
  DateTime? _previewStart;
  DateTime? _previewEnd;
  int _originDayIndex = 0;
  double _cumulativeDx = 0;
  double _cumulativeDy = 0;

  /// The event currently being dragged, if any.
  TimeGridEvent? get activeEvent => _activeEvent;

  /// Snapped preview start time during an active drag.
  DateTime? get previewStart => _previewStart;

  /// Snapped preview end time during an active drag.
  DateTime? get previewEnd => _previewEnd;

  /// Whether a drag gesture is currently active.
  bool get isActive => _activeEvent != null;

  /// Begins a drag operation for [event] starting on [originDayIndex].
  void start(TimeGridEvent event, int originDayIndex) {
    _activeEvent = event;
    _originDayIndex = originDayIndex;
    _previewStart = event.start;
    _previewEnd = event.end;
    _cumulativeDx = 0;
    _cumulativeDy = 0;
  }

  /// Applies a pointer delta `(dx, dy)` and recomputes snapped preview bounds.
  void update({
    required double dx,
    required double dy,
    required List<DateTime> days,
    required double columnWidth,
    required double hourHeight,
    required int snapMinutes,
    required int startHour,
    required int endHour,
    bool isRtl = false,
  }) {
    final event = _activeEvent;
    if (event == null || days.isEmpty || columnWidth <= 0 || hourHeight <= 0) {
      return;
    }

    _cumulativeDx += dx;
    _cumulativeDy += dy;

    final rawShift = (_cumulativeDx / columnWidth).round();
    final dayShift = isRtl ? -rawShift : rawShift;
    final targetIndex = (_originDayIndex + dayShift).clamp(0, days.length - 1);
    final targetDay = days[targetIndex];
    final deltaMinutes = (_cumulativeDy / hourHeight) * 60.0;

    final next = TimelineSnapMath.computeMovedRange(
      event: event,
      targetDay: targetDay,
      deltaMinutes: deltaMinutes,
      snapMinutes: snapMinutes,
      startHour: startHour,
      endHour: endHour,
    );
    _previewStart = next.start;
    _previewEnd = next.end;
  }

  /// Completes the drag and returns `(oldEvent, newEvent)` if bounds changed,
  /// or `null` if unchanged or inactive.
  ({TimeGridEvent oldEvent, TimeGridEvent newEvent})? end() {
    final event = _activeEvent;
    final start = _previewStart;
    final end = _previewEnd;
    _reset();
    if (event == null || start == null || end == null) return null;
    if (start == event.start && end == event.end) return null;
    return (oldEvent: event, newEvent: event.copyWith(start: start, end: end));
  }

  /// Cancels the active drag and restores original state without updating.
  void cancel() {
    _reset();
  }

  void _reset() {
    _activeEvent = null;
    _previewStart = null;
    _previewEnd = null;
    _originDayIndex = 0;
    _cumulativeDx = 0;
    _cumulativeDy = 0;
  }
}
