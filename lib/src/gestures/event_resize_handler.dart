import '../models/time_grid_event.dart';
import 'timeline_snap_math.dart';

/// State and update handler for resizing an event's top or bottom edge.
class EventResizeHandler {
  TimeGridEvent? _activeEvent;
  bool _isTopEdge = false;
  DateTime? _previewStart;
  DateTime? _previewEnd;
  double _cumulativeDy = 0;

  /// The event currently being resized, if any.
  TimeGridEvent? get activeEvent => _activeEvent;

  /// Snapped preview start time during an active resize.
  DateTime? get previewStart => _previewStart;

  /// Snapped preview end time during an active resize.
  DateTime? get previewEnd => _previewEnd;

  /// Whether a resize gesture is currently active.
  bool get isActive => _activeEvent != null;

  /// Begins a resize operation for [event] on either the top or bottom edge.
  void start(TimeGridEvent event, {required bool isTopEdge}) {
    _activeEvent = event;
    _isTopEdge = isTopEdge;
    _previewStart = event.start;
    _previewEnd = event.end;
    _cumulativeDy = 0;
  }

  /// Applies a vertical pointer delta [dy] and recomputes snapped bounds.
  void update({
    required double dy,
    required double hourHeight,
    required int snapMinutes,
    required int minDurationMinutes,
    required int startHour,
    required int endHour,
  }) {
    final event = _activeEvent;
    if (event == null || hourHeight <= 0) return;

    _cumulativeDy += dy;
    final deltaMinutes = (_cumulativeDy / hourHeight) * 60.0;

    final next = TimelineSnapMath.computeResizedRange(
      event: event,
      isTopEdge: _isTopEdge,
      deltaMinutes: deltaMinutes,
      snapMinutes: snapMinutes,
      minDurationMinutes: minDurationMinutes,
      startHour: startHour,
      endHour: endHour,
    );
    _previewStart = next.start;
    _previewEnd = next.end;
  }

  /// Completes the resize and returns `(oldEvent, newEvent)` if bounds changed,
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

  /// Cancels the active resize without firing an update.
  void cancel() {
    _reset();
  }

  void _reset() {
    _activeEvent = null;
    _isTopEdge = false;
    _previewStart = null;
    _previewEnd = null;
    _cumulativeDy = 0;
  }
}
