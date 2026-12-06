import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/date_engine.dart';
import '../engine/event_layout_engine.dart';
import '../gestures/event_drag_handler.dart';
import '../gestures/event_resize_handler.dart';
import '../gestures/timeline_snap_math.dart';
import '../models/time_grid_builders.dart';
import '../models/time_grid_event.dart';
import '../theme/time_grid_theme_data.dart';
import 'current_time_indicator.dart';
import 'timeline_event_card.dart';
import 'timeline_overlays.dart';

/// Single day column in the timeline grid, rendering events, touch resize
/// handles, drag/resize ghost previews, and the current-time indicator.
class TimelineDayColumn extends StatelessWidget {
  /// Creates a [TimelineDayColumn].
  const TimelineDayColumn({
    super.key,
    required this.day,
    required this.dayIndex,
    required this.days,
    required this.layoutItems,
    required this.columnWidth,
    required this.timelineHeight,
    required this.isToday,
    required this.theme,
    required this.startHour,
    required this.endHour,
    required this.slotInterval,
    required this.snapInterval,
    required this.minEventDuration,
    required this.hourHeight,
    required this.use24HourFormat,
    required this.showCurrentTimeIndicator,
    required this.enableDrag,
    required this.enableResize,
    required this.enableCreate,
    required this.dragHandler,
    required this.resizeHandler,
    required this.onStateChanged,
    required this.onUpdateAutoScroll,
    required this.onStopAutoScroll,
    this.selectedEventId,
    this.localeName,
    this.eventBuilder,
    this.onEventTap,
    this.onEventCreate,
    this.onEventUpdate,
  });

  /// Date of this column.
  final DateTime day;

  /// Index of this column in [days].
  final int dayIndex;

  /// All visible column dates.
  final List<DateTime> days;

  /// Pre-computed overlap layout items for [day].
  final List<EventLayoutItem> layoutItems;

  /// Width of this column in logical pixels.
  final double columnWidth;

  /// Total vertical height of the timeline.
  final double timelineHeight;

  /// Whether [day] is today.
  final bool isToday;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// First visible hour.
  final int startHour;

  /// Exclusive end hour.
  final int endHour;

  /// Visual grid slot interval.
  final Duration slotInterval;

  /// Snapping increment.
  final Duration snapInterval;

  /// Minimum event duration.
  final Duration minEventDuration;

  /// Pixel height per hour.
  final double hourHeight;

  /// Whether to use 24-hour formatting.
  final bool use24HourFormat;

  /// Whether to render the current-time indicator.
  final bool showCurrentTimeIndicator;

  /// Whether drag-to-move is enabled.
  final bool enableDrag;

  /// Whether edge-resize is enabled.
  final bool enableResize;

  /// Whether empty-slot long-press creation is enabled.
  final bool enableCreate;

  /// Shared drag state handler.
  final EventDragHandler dragHandler;

  /// Shared resize state handler.
  final EventResizeHandler resizeHandler;

  /// Triggers a parent rebuild when drag/resize preview state changes.
  final VoidCallback onStateChanged;

  /// Updates edge auto-scrolling for the given global pointer position.
  final void Function(Offset globalPosition) onUpdateAutoScroll;

  /// Stops edge auto-scrolling.
  final VoidCallback onStopAutoScroll;

  /// Currently selected event id, if any.
  final String? selectedEventId;

  /// Optional locale tag for time formatting.
  final String? localeName;

  /// Optional custom event builder.
  final TimeGridEventBuilder? eventBuilder;

  /// Called when an event is tapped.
  final void Function(TimeGridEvent event)? onEventTap;

  /// Called when an empty slot is long-pressed.
  final void Function(DateTime start, DateTime end)? onEventCreate;

  /// Called when a drag or resize completes with changed bounds.
  final void Function(TimeGridEvent oldEvent, TimeGridEvent newEvent)?
  onEventUpdate;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final scheme = Theme.of(context).colorScheme;
    final borderColor = theme.gridLineColor ?? scheme.outlineVariant;

    return GestureDetector(
      key: ValueKey<String>('day_column_${day.year}-${day.month}-${day.day}'),
      behavior: HitTestBehavior.translucent,
      onLongPressStart: (enableCreate && onEventCreate != null)
          ? (details) => _handleEmptySlotLongPress(details.localPosition.dy)
          : null,
      child: Container(
        width: columnWidth,
        height: timelineHeight,
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: borderColor, width: 0.5),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final item in layoutItems)
              ..._buildEventAndHandles(item, isRtl),
            ..._buildGhostIfInDay(),
            if (isToday && showCurrentTimeIndicator)
              CurrentTimeIndicator(
                startHour: startHour,
                endHour: endHour,
                hourHeight: hourHeight,
                color: theme.currentTimeIndicatorColor ?? scheme.error,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildEventAndHandles(EventLayoutItem item, bool isRtl) {
    final startMin = _minutesInDay(day, item.segmentStart);
    final endMin = _minutesInDay(day, item.segmentEnd);
    final visibleStartMin = (startHour * 60).toDouble();
    final visibleEndMin = (endHour * 60).toDouble();
    final clampedStart = math.max(startMin, visibleStartMin);
    final clampedEnd = math.min(endMin, visibleEndMin);
    if (clampedEnd <= clampedStart) return const <Widget>[];

    final event = item.event;
    final isSelected = selectedEventId == event.id;
    final isDragging =
        dragHandler.activeEvent?.id == event.id ||
        resizeHandler.activeEvent?.id == event.id;

    final top = ((clampedStart - visibleStartMin) / 60.0) * hourHeight;
    final height = ((clampedEnd - clampedStart) / 60.0) * hourHeight;
    final left = item.leftFraction * columnWidth;
    final width = item.widthFraction * columnWidth;

    final isInteractive =
        TimelineSnapMath.isInteractiveTimedEvent(event) &&
        onEventUpdate != null;
    final canDrag = isInteractive && enableDrag;
    final canResize = isInteractive && enableResize;

    return [
      PositionedDirectional(
        start: left,
        top: top,
        width: width,
        height: height,
        child: TimelineEventCard(
          key: ValueKey<String>('event_${event.id}'),
          event: event,
          size: Size(width, height),
          theme: theme,
          use24HourFormat: use24HourFormat,
          isSelected: isSelected,
          isDragging: isDragging,
          canDrag: canDrag,
          canResize: canResize,
          localeName: localeName,
          eventBuilder: eventBuilder,
          onTap: () => onEventTap?.call(event),
          onDragStart: () {
            dragHandler.start(event, dayIndex);
            onStateChanged();
          },
          onDragUpdate: (delta, globalPos) {
            onUpdateAutoScroll(globalPos);
            dragHandler.update(
              dx: delta.dx,
              dy: delta.dy,
              days: days,
              columnWidth: columnWidth,
              hourHeight: hourHeight,
              snapMinutes: snapInterval.inMinutes,
              startHour: startHour,
              endHour: endHour,
              isRtl: isRtl,
            );
            onStateChanged();
          },
          onDragEnd: _finishDrag,
          onDragCancel: () {
            onStopAutoScroll();
            dragHandler.cancel();
            onStateChanged();
          },
          onResizeStart: (isTop) {
            resizeHandler.start(event, isTopEdge: isTop);
            onStateChanged();
          },
          onResizeUpdate: (dy, globalPos) {
            onUpdateAutoScroll(globalPos);
            resizeHandler.update(
              dy: dy,
              hourHeight: hourHeight,
              snapMinutes: snapInterval.inMinutes,
              minDurationMinutes: minEventDuration.inMinutes,
              startHour: startHour,
              endHour: endHour,
            );
            onStateChanged();
          },
          onResizeEnd: _finishResize,
          onResizeCancel: () {
            onStopAutoScroll();
            resizeHandler.cancel();
            onStateChanged();
          },
          onKeyboardMove: (dayDelta, snapSteps) {
            final effectiveDelta = isRtl ? -dayDelta : dayDelta;
            final next = TimelineSnapMath.computeMovedRange(
              event: event,
              targetDay: DateEngine.addDays(event.start, effectiveDelta),
              deltaMinutes: (snapSteps * snapInterval.inMinutes).toDouble(),
              snapMinutes: snapInterval.inMinutes,
              startHour: startHour,
              endHour: endHour,
            );
            if (next.start != event.start || next.end != event.end) {
              onEventUpdate?.call(
                event,
                event.copyWith(start: next.start, end: next.end),
              );
            }
          },
          onKeyboardResize: (snapSteps) {
            final next = TimelineSnapMath.computeResizedRange(
              event: event,
              isTopEdge: false,
              deltaMinutes: (snapSteps * snapInterval.inMinutes).toDouble(),
              snapMinutes: snapInterval.inMinutes,
              minDurationMinutes: minEventDuration.inMinutes,
              startHour: startHour,
              endHour: endHour,
            );
            if (next.start != event.start || next.end != event.end) {
              onEventUpdate?.call(
                event,
                event.copyWith(start: next.start, end: next.end),
              );
            }
          },
          onKeyboardCancel: () {
            onStopAutoScroll();
            dragHandler.cancel();
            resizeHandler.cancel();
            onStateChanged();
          },
        ),
      ),
      if (isSelected && canResize) ...[
        _touchHandle(event, left, top, width, true),
        _touchHandle(event, left, top + height, width, false),
      ],
    ];
  }

  Widget _touchHandle(
    TimeGridEvent event,
    double left,
    double edgeY,
    double width,
    bool isTopEdge,
  ) {
    return TimelineTouchResizeHandle(
      key: ValueKey<String>(
        'resize_${isTopEdge ? 'top' : 'bottom'}_${event.id}',
      ),
      left: left,
      edgeY: edgeY,
      width: width,
      theme: theme,
      onVerticalDragStart: (_) {
        resizeHandler.start(event, isTopEdge: isTopEdge);
        onStateChanged();
      },
      onVerticalDragUpdate: (details) {
        onUpdateAutoScroll(details.globalPosition);
        resizeHandler.update(
          dy: details.delta.dy,
          hourHeight: hourHeight,
          snapMinutes: snapInterval.inMinutes,
          minDurationMinutes: minEventDuration.inMinutes,
          startHour: startHour,
          endHour: endHour,
        );
        onStateChanged();
      },
      onVerticalDragEnd: (_) => _finishResize(),
      onVerticalDragCancel: () {
        onStopAutoScroll();
        resizeHandler.cancel();
        onStateChanged();
      },
    );
  }

  List<Widget> _buildGhostIfInDay() {
    final pStart = dragHandler.isActive
        ? dragHandler.previewStart
        : resizeHandler.previewStart;
    final pEnd = dragHandler.isActive
        ? dragHandler.previewEnd
        : resizeHandler.previewEnd;
    final title = dragHandler.isActive
        ? dragHandler.activeEvent?.title
        : resizeHandler.activeEvent?.title;
    if (pStart == null || pEnd == null || !DateEngine.isSameDay(pStart, day)) {
      return const <Widget>[];
    }
    return [
      TimelineDragGhost(
        day: day,
        previewStart: pStart,
        previewEnd: pEnd,
        title: title ?? '',
        columnWidth: columnWidth,
        startHour: startHour,
        hourHeight: hourHeight,
        theme: theme,
      ),
    ];
  }

  void _finishDrag() {
    onStopAutoScroll();
    final result = dragHandler.end();
    onStateChanged();
    if (result != null) {
      onEventUpdate?.call(result.oldEvent, result.newEvent);
    }
  }

  void _finishResize() {
    onStopAutoScroll();
    final result = resizeHandler.end();
    onStateChanged();
    if (result != null) {
      onEventUpdate?.call(result.oldEvent, result.newEvent);
    }
  }

  void _handleEmptySlotLongPress(double localY) {
    final snapMin = math.max(1, snapInterval.inMinutes);
    final duration = slotInterval >= minEventDuration
        ? slotInterval
        : minEventDuration;
    final rawMin = (localY / hourHeight) * 60.0 + startHour * 60.0;
    final snappedMin = (rawMin / snapMin).floor() * snapMin;
    final minAllowed = startHour * 60;
    final maxAllowed = math.max(minAllowed, endHour * 60 - duration.inMinutes);
    final clampedStartMin = snappedMin.clamp(minAllowed, maxAllowed);
    final start = DateTime(
      day.year,
      day.month,
      day.day,
    ).add(Duration(minutes: clampedStartMin));
    onEventCreate?.call(start, start.add(duration));
  }

  double _minutesInDay(DateTime day, DateTime dt) {
    if (!DateEngine.isSameDay(day, dt)) {
      return dt.isAfter(day) ? 24 * 60.0 : 0.0;
    }
    return dt.hour * 60.0 + dt.minute + dt.second / 60.0;
  }
}
