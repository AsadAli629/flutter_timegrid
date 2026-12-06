import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../engine/date_engine.dart';
import '../engine/event_filter_engine.dart';
import '../models/time_grid_builders.dart';
import '../models/time_grid_event.dart';
import '../theme/time_grid_theme_data.dart';
import '../utils/color_contrast.dart';

/// Monthly calendar grid view with `+N more` overflow and date/event taps.
class MonthView extends StatelessWidget {
  /// Creates a [MonthView].
  const MonthView({
    super.key,
    required this.selectedDate,
    required this.events,
    required this.theme,
    required this.firstDayOfWeek,
    required this.startHour,
    required this.endHour,
    required this.slotInterval,
    required this.minEventDuration,
    required this.enableCreate,
    this.localeName,
    this.onEventTap,
    this.onDateTap,
    this.onEventCreate,
    this.onSwipeNext,
    this.onSwipePrevious,
    this.dateCellBuilder,
  });

  /// Currently selected date determining which month is displayed.
  final DateTime selectedDate;

  /// All events passed to the calendar.
  final List<TimeGridEvent> events;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// First weekday (`1..7`, `DateTime.monday..DateTime.sunday`).
  final int firstDayOfWeek;

  /// Timeline start hour used to compute default `onEventCreate` time.
  final int startHour;

  /// Timeline end hour used to clamp default `onEventCreate` time.
  final int endHour;

  /// Default duration for `onEventCreate`.
  final Duration slotInterval;

  /// Minimum duration for `onEventCreate`.
  final Duration minEventDuration;

  /// Whether long-pressing a cell triggers [onEventCreate].
  final bool enableCreate;

  /// Optional locale tag for `intl` formatting.
  final String? localeName;

  /// Called when an event pill is tapped.
  final void Function(TimeGridEvent event)? onEventTap;

  /// Called when a date cell is tapped.
  final void Function(DateTime date)? onDateTap;

  /// Called when a date cell is long-pressed with default `[start, end)` bounds.
  final void Function(DateTime start, DateTime end)? onEventCreate;

  /// Called on horizontal swipe to the next month.
  final VoidCallback? onSwipeNext;

  /// Called on horizontal swipe to the previous month.
  final VoidCallback? onSwipePrevious;

  /// Optional custom cell builder.
  final TimeGridDateCellBuilder? dateCellBuilder;

  @override
  Widget build(BuildContext context) {
    final gridDays = DateEngine.monthGridDays(
      selectedDate,
      firstDayOfWeek: firstDayOfWeek,
    );
    final eventsByDay = EventFilterEngine.eventsByDayForMonth(events, gridDays);
    final weekCount = gridDays.length ~/ 7;
    final today = DateEngine.startOfDay(DateTime.now());
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -300) {
          if (isRtl) {
            onSwipePrevious?.call();
          } else {
            onSwipeNext?.call();
          }
        } else if (velocity > 300) {
          if (isRtl) {
            onSwipeNext?.call();
          } else {
            onSwipePrevious?.call();
          }
        }
      },
      child: Container(
        color: theme.backgroundColor,
        child: Column(
          children: [
            _buildWeekdayHeader(gridDays.sublist(0, 7)),
            Divider(height: 1, thickness: 1, color: theme.gridLineColor),
            Expanded(
              child: Column(
                children: [
                  for (var w = 0; w < weekCount; w++)
                    Expanded(
                      child: Row(
                        key: ValueKey<String>('month_week_row_$w'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var d = 0; d < 7; d++)
                            _buildCell(
                              context,
                              gridDays[w * 7 + d],
                              eventsByDay[gridDays[w * 7 + d]] ??
                                  const <TimeGridEvent>[],
                              today,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayHeader(List<DateTime> firstWeek) {
    final weekdayFmt = DateFormat.E(localeName);
    return Container(
      color: theme.surfaceColor,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          for (final day in firstWeek)
            Expanded(
              child: Center(
                child: Text(
                  weekdayFmt.format(day),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.dayHeaderTextStyle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    DateTime day,
    List<TimeGridEvent> dayEvents,
    DateTime today,
  ) {
    final isCurrentMonth =
        day.year == selectedDate.year && day.month == selectedDate.month;
    final isToday = DateEngine.isSameDay(day, today);
    final isSelected = DateEngine.isSameDay(day, selectedDate);
    final cellKey = ValueKey<String>(
      'month_cell_${day.year}-${day.month}-${day.day}',
    );

    final scheme = Theme.of(context).colorScheme;
    final borderColor = theme.gridLineColor ?? scheme.outlineVariant;
    final highlightColor =
        theme.todayHighlightColor ?? theme.primaryColor ?? scheme.primary;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cellSemanticLabel =
        '${DateFormat.yMMMMEEEEd(localeName).format(day)}, '
        '${dayEvents.length} ${dayEvents.length == 1 ? 'event' : 'events'}';

    if (dateCellBuilder != null) {
      return Expanded(
        child: Semantics(
          key: cellKey,
          container: true,
          button: true,
          label: cellSemanticLabel,
          child: InkWell(
            onTap: onDateTap != null ? () => onDateTap!(day) : null,
            onLongPress: (enableCreate && onEventCreate != null)
                ? () => _fireDefaultCreate(day)
                : null,
            child: dateCellBuilder!(
              context,
              day,
              dayEvents,
              isCurrentMonth,
              isToday,
              isSelected,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: Semantics(
        key: cellKey,
        container: true,
        button: true,
        label: cellSemanticLabel,
        child: InkWell(
          onTap: onDateTap != null ? () => onDateTap!(day) : null,
          onLongPress: (enableCreate && onEventCreate != null)
              ? () => _fireDefaultCreate(day)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? theme.selectionColor : null,
              border: BorderDirectional(
                top: BorderSide(color: borderColor, width: 0.5),
                start: BorderSide(color: borderColor, width: 0.5),
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final headerHeight = math.max(20.0, 16.0 * textScale + 4.0);
                final pillHeight = math.max(18.0, 14.0 * textScale + 4.0);
                final availableForEvents = math.max(
                  0.0,
                  constraints.maxHeight - headerHeight,
                );
                final maxSlots = (availableForEvents / pillHeight).floor();
                final hasOverflow =
                    dayEvents.length > maxSlots && maxSlots >= 1;
                final visibleCount = hasOverflow
                    ? math.max(0, maxSlots - 1)
                    : math.min(dayEvents.length, maxSlots);
                final overflowCount = dayEvents.length - visibleCount;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: headerHeight,
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: isToday
                              ? BoxDecoration(
                                  color: highlightColor,
                                  borderRadius: BorderRadius.circular(10),
                                )
                              : null,
                          child: Text(
                            '${day.day}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.dayHeaderTextStyle?.copyWith(
                              fontSize: 11,
                              fontWeight: isToday || isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isToday
                                  ? scheme.onPrimary
                                  : isCurrentMonth
                                  ? null
                                  : theme.dayHeaderTextStyle?.color?.withValues(
                                      alpha: 0.45,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    for (var i = 0; i < visibleCount; i++)
                      _buildEventPill(dayEvents[i]),
                    if (overflowCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          '+$overflowCount more',
                          key: ValueKey<String>(
                            'month_more_${day.year}-${day.month}-${day.day}',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.timeLabelTextStyle?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventPill(TimeGridEvent event) {
    return GestureDetector(
      key: ValueKey<String>('month_event_${event.id}'),
      onTap: onEventTap != null ? () => onEventTap!(event) : null,
      child: Container(
        height: 16,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: event.color ?? theme.eventDefaultColor,
          borderRadius: BorderRadius.circular(3),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: event.color != null
              ? (theme.eventTitleTextStyle?.copyWith(
                      color: ColorContrast.contrastingTextColor(event.color!),
                    ) ??
                    TextStyle(
                      color: ColorContrast.contrastingTextColor(event.color!),
                      fontSize: 10,
                    ))
              : theme.eventTitleTextStyle?.copyWith(fontSize: 10),
        ),
      ),
    );
  }

  void _fireDefaultCreate(DateTime day) {
    final duration = slotInterval >= minEventDuration
        ? slotInterval
        : minEventDuration;
    final defaultHour = (startHour <= 9 && endHour > 9) ? 9 : startHour;
    final maxStartMin = math.max(
      startHour * 60,
      endHour * 60 - duration.inMinutes,
    );
    final startMin = math.min(defaultHour * 60, maxStartMin);
    final start = DateTime(
      day.year,
      day.month,
      day.day,
    ).add(Duration(minutes: startMin));
    onEventCreate?.call(start, start.add(duration));
  }
}
