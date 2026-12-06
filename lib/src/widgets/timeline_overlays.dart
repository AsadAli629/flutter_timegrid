import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/date_engine.dart';
import '../theme/time_grid_theme_data.dart';

/// Row of weekday + day-number headers above the timeline columns.
class TimelineDayHeadersRow extends StatelessWidget {
  /// Creates a [TimelineDayHeadersRow].
  const TimelineDayHeadersRow({
    super.key,
    required this.days,
    required this.today,
    required this.columnWidth,
    required this.height,
    required this.theme,
    this.localeName,
    this.onClearSelection,
    this.onDateTap,
  });

  /// Visible local-midnight dates.
  final List<DateTime> days;

  /// Today's local-midnight date.
  final DateTime today;

  /// Width of each day column.
  final double columnWidth;

  /// Minimum height of the header row.
  final double height;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Optional locale tag for `intl` formatting.
  final String? localeName;

  /// Called when tapping a header clears active event selection.
  final VoidCallback? onClearSelection;

  /// Called when a day header is tapped.
  final void Function(DateTime date)? onDateTap;

  @override
  Widget build(BuildContext context) {
    final weekdayFmt = DateFormat.E(localeName);
    final dayFmt = DateFormat.d(localeName);
    final borderColor =
        theme.gridLineColor ?? Theme.of(context).colorScheme.outlineVariant;
    final highlightColor =
        theme.todayHighlightColor ??
        theme.primaryColor ??
        Theme.of(context).colorScheme.primary;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Row(
        children: [
          for (final day in days)
            Semantics(
              button: true,
              label: DateFormat.yMMMMEEEEd(localeName).format(day),
              child: InkWell(
                onTap: () {
                  onClearSelection?.call();
                  onDateTap?.call(day);
                },
                child: Container(
                  width: columnWidth,
                  constraints: BoxConstraints(minHeight: height),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: borderColor, width: 0.5),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekdayFmt.format(day),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.dayHeaderTextStyle?.copyWith(
                          color: DateEngine.isSameDay(day, today)
                              ? highlightColor
                              : null,
                        ),
                      ),
                      Text(
                        dayFmt.format(day),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.dayHeaderTextStyle?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: DateEngine.isSameDay(day, today)
                              ? highlightColor
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Minimum 44 dp touch resize handle rendered on top/bottom edges of a
/// selected event.
class TimelineTouchResizeHandle extends StatelessWidget {
  /// Creates a [TimelineTouchResizeHandle].
  const TimelineTouchResizeHandle({
    super.key,
    required this.left,
    required this.edgeY,
    required this.width,
    required this.theme,
    required this.onVerticalDragStart,
    required this.onVerticalDragUpdate,
    required this.onVerticalDragEnd,
    required this.onVerticalDragCancel,
  });

  /// Start-side offset of the parent event card.
  final double left;

  /// Vertical position of the target edge.
  final double edgeY;

  /// Width of the parent event card.
  final double width;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Called when vertical resize drag starts.
  final GestureDragStartCallback onVerticalDragStart;

  /// Called when vertical resize drag updates.
  final GestureDragUpdateCallback onVerticalDragUpdate;

  /// Called when vertical resize drag ends.
  final GestureDragEndCallback onVerticalDragEnd;

  /// Called when vertical resize drag is cancelled.
  final GestureDragCancelCallback onVerticalDragCancel;

  @override
  Widget build(BuildContext context) {
    const handleSize = 44.0;
    final handleColor =
        theme.todayHighlightColor ??
        theme.primaryColor ??
        Theme.of(context).colorScheme.primary;
    return PositionedDirectional(
      start: left + (width - handleSize) / 2,
      top: edgeY - handleSize / 2,
      width: handleSize,
      height: handleSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onVerticalDragStart: onVerticalDragStart,
        onVerticalDragUpdate: onVerticalDragUpdate,
        onVerticalDragEnd: onVerticalDragEnd,
        onVerticalDragCancel: onVerticalDragCancel,
        child: Center(
          child: Container(
            width: 24,
            height: 6,
            decoration: BoxDecoration(
              color: handleColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}

/// Live preview ghost rendered while dragging or resizing an event.
class TimelineDragGhost extends StatelessWidget {
  /// Creates a [TimelineDragGhost].
  const TimelineDragGhost({
    super.key,
    required this.day,
    required this.previewStart,
    required this.previewEnd,
    required this.title,
    required this.columnWidth,
    required this.startHour,
    required this.hourHeight,
    required this.theme,
  });

  /// Column date being rendered.
  final DateTime day;

  /// Snapped preview start time.
  final DateTime previewStart;

  /// Snapped preview end time.
  final DateTime previewEnd;

  /// Event title shown in the ghost.
  final String title;

  /// Width of the day column.
  final double columnWidth;

  /// First visible hour of the timeline.
  final int startHour;

  /// Pixel height per hour.
  final double hourHeight;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  @override
  Widget build(BuildContext context) {
    final visibleStartMin = startHour * 60.0;
    final startMin = previewStart.hour * 60.0 + previewStart.minute;
    final endMin = DateEngine.isSameDay(day, previewEnd)
        ? previewEnd.hour * 60.0 + previewEnd.minute
        : 24 * 60.0;
    final top = ((startMin - visibleStartMin) / 60.0) * hourHeight;
    final height = math.max(4.0, ((endMin - startMin) / 60.0) * hourHeight);
    final borderColor =
        theme.todayHighlightColor ??
        theme.primaryColor ??
        Theme.of(context).colorScheme.primary;

    return PositionedDirectional(
      start: 2,
      top: top,
      width: math.max(0.0, columnWidth - 4),
      height: height,
      child: IgnorePointer(
        child: Container(
          key: const ValueKey<String>('timegrid_drag_ghost'),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: theme.dragGhostColor,
            borderRadius: theme.eventBorderRadius,
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.eventTitleTextStyle,
          ),
        ),
      ),
    );
  }
}
