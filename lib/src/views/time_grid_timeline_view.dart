import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/date_engine.dart';
import '../engine/event_filter_engine.dart';
import '../engine/event_layout_engine.dart';
import '../gestures/edge_auto_scroller.dart';
import '../gestures/event_drag_handler.dart';
import '../gestures/event_resize_handler.dart';
import '../models/time_grid_builders.dart';
import '../models/time_grid_event.dart';
import '../theme/time_grid_theme_data.dart';
import '../widgets/all_day_strip.dart';
import '../widgets/timeline_day_column.dart';
import '../widgets/timeline_grid.dart';
import '../widgets/timeline_overlays.dart';

/// Shared hourly timeline view used by Day, Three-Day, and Week views.
class TimeGridTimelineView extends StatefulWidget {
  /// Creates a [TimeGridTimelineView].
  const TimeGridTimelineView({
    super.key,
    required this.days,
    required this.events,
    required this.theme,
    required this.startHour,
    required this.endHour,
    required this.slotInterval,
    required this.snapInterval,
    required this.minEventDuration,
    required this.hourHeight,
    required this.minColumnWidth,
    required this.use24HourFormat,
    required this.showCurrentTimeIndicator,
    required this.showAllDaySection,
    required this.enableDrag,
    required this.enableResize,
    required this.enableCreate,
    this.selectedEventId,
    this.localeName,
    this.onEventTap,
    this.onEventCreate,
    this.onEventUpdate,
    this.onClearSelection,
    this.onDateTap,
    this.onSwipeNext,
    this.onSwipePrevious,
    this.eventBuilder,
  });

  /// Ordered list of local-midnight dates to render as columns.
  final List<DateTime> days;

  /// All events passed to the calendar.
  final List<TimeGridEvent> events;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// First visible hour (`0..23`).
  final int startHour;

  /// Exclusive end hour (`1..24`).
  final int endHour;

  /// Visual grid subdivision interval.
  final Duration slotInterval;

  /// Snapping increment for drag, resize, and creation.
  final Duration snapInterval;

  /// Minimum duration for resized and created events.
  final Duration minEventDuration;

  /// Height of one hour in logical pixels.
  final double hourHeight;

  /// Minimum width per day column before horizontal scrolling activates.
  final double minColumnWidth;

  /// Whether to format times in 24-hour format.
  final bool use24HourFormat;

  /// Whether to draw the current-time indicator line on today's column.
  final bool showCurrentTimeIndicator;

  /// Whether to show the all-day event strip above the hourly grid.
  final bool showAllDaySection;

  /// Whether drag-to-move is enabled.
  final bool enableDrag;

  /// Whether edge-resize is enabled.
  final bool enableResize;

  /// Whether long-pressing an empty slot triggers [onEventCreate].
  final bool enableCreate;

  /// Currently selected event id, if any.
  final String? selectedEventId;

  /// Optional locale tag for `intl` formatting.
  final String? localeName;

  /// Called when an event is tapped.
  final void Function(TimeGridEvent event)? onEventTap;

  /// Called when an empty slot is long-pressed.
  final void Function(DateTime start, DateTime end)? onEventCreate;

  /// Called on release after a drag move or edge resize.
  final void Function(TimeGridEvent oldEvent, TimeGridEvent newEvent)?
  onEventUpdate;

  /// Called when tapping empty grid space clears the active selection.
  final VoidCallback? onClearSelection;

  /// Called when a day column header is tapped.
  final void Function(DateTime date)? onDateTap;

  /// Called on horizontal swipe to the next period.
  final VoidCallback? onSwipeNext;

  /// Called on horizontal swipe to the previous period.
  final VoidCallback? onSwipePrevious;

  /// Optional custom event card builder.
  final TimeGridEventBuilder? eventBuilder;

  /// Debug-only counter incremented when per-day layouts are recomputed.
  @visibleForTesting
  static int debugLayoutComputeCount = 0;

  @override
  State<TimeGridTimelineView> createState() => _TimeGridTimelineViewState();
}

class _TimeGridTimelineViewState extends State<TimeGridTimelineView> {
  static const double _dayHeaderHeight = 48.0;

  late final ScrollController _verticalController;
  late final ScrollController _headerHorizontalController;
  late final ScrollController _gridHorizontalController;
  final EventDragHandler _dragHandler = EventDragHandler();
  final EventResizeHandler _resizeHandler = EventResizeHandler();
  final EdgeAutoScroller _autoScroller = EdgeAutoScroller();
  final GlobalKey _viewportKey = GlobalKey();
  bool _isSyncingHorizontal = false;
  late Map<DateTime, List<EventLayoutItem>> _cachedLayoutByDay;
  late Map<DateTime, List<TimeGridEvent>> _cachedAllDayByDay;

  @override
  void initState() {
    super.initState();
    _verticalController = ScrollController();
    _headerHorizontalController = ScrollController()
      ..addListener(_syncFromHeader);
    _gridHorizontalController = ScrollController()..addListener(_syncFromGrid);
    _recomputeLayouts();
  }

  @override
  void didUpdateWidget(covariant TimeGridTimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.events, widget.events) ||
        !_daysEqual(oldWidget.days, widget.days)) {
      _recomputeLayouts();
    }
  }

  bool _daysEqual(List<DateTime> a, List<DateTime> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _recomputeLayouts() {
    assert(() {
      TimeGridTimelineView.debugLayoutComputeCount++;
      return true;
    }());
    if (widget.days.isEmpty) {
      _cachedLayoutByDay = const <DateTime, List<EventLayoutItem>>{};
      _cachedAllDayByDay = const <DateTime, List<TimeGridEvent>>{};
      return;
    }

    final rangeStart = DateEngine.startOfDay(widget.days.first);
    final rangeEnd = DateEngine.addDays(
      DateEngine.startOfDay(widget.days.last),
      1,
    );
    final visibleEvents = EventFilterEngine.eventsForRange(
      widget.events,
      rangeStart,
      rangeEnd,
    );

    _cachedLayoutByDay = {
      for (final d in widget.days)
        d: EventLayoutEngine.layout(visibleEvents, day: d),
    };
    _cachedAllDayByDay = {
      for (final d in widget.days)
        d: EventFilterEngine.allDayEventsForDay(visibleEvents, d),
    };
  }

  @override
  void dispose() {
    _autoScroller.dispose();
    _verticalController.dispose();
    _headerHorizontalController
      ..removeListener(_syncFromHeader)
      ..dispose();
    _gridHorizontalController
      ..removeListener(_syncFromGrid)
      ..dispose();
    super.dispose();
  }

  void _syncFromHeader() {
    if (_isSyncingHorizontal || !_gridHorizontalController.hasClients) return;
    _isSyncingHorizontal = true;
    _gridHorizontalController.jumpTo(_headerHorizontalController.offset);
    _isSyncingHorizontal = false;
  }

  void _syncFromGrid() {
    if (_isSyncingHorizontal || !_headerHorizontalController.hasClients) return;
    _isSyncingHorizontal = true;
    _headerHorizontalController.jumpTo(_gridHorizontalController.offset);
    _isSyncingHorizontal = false;
  }

  void _updateAutoScroll(Offset globalPosition) {
    final renderObject = _viewportKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;
    final rect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
    _autoScroller.update(
      globalPosition: globalPosition,
      viewport: rect,
      verticalController: _verticalController,
      horizontalController: _gridHorizontalController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = widget.endHour - widget.startHour;
    final timelineHeight = totalHours * widget.hourHeight;
    final today = DateEngine.startOfDay(DateTime.now());
    final allDayByDay = _cachedAllDayByDay;
    final hasAnyAllDay =
        widget.showAllDaySection &&
        allDayByDay.values.any((list) => list.isNotEmpty);

    final timeGutterWidth = widget.theme.timeLabelWidth;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableColumnsWidth = math.max(
          0.0,
          constraints.maxWidth - timeGutterWidth,
        );
        final columnCount = widget.days.length;
        final naturalColumnWidth = columnCount > 0
            ? availableColumnsWidth / columnCount
            : 0.0;
        final needsHorizontalScroll =
            naturalColumnWidth < widget.minColumnWidth;
        final columnWidth = needsHorizontalScroll
            ? widget.minColumnWidth
            : naturalColumnWidth;
        final totalColumnsWidth = columnWidth * columnCount;
        final isInteracting = _dragHandler.isActive || _resizeHandler.isActive;

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (needsHorizontalScroll || isInteracting)
              ? null
              : (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity < -300) {
                    if (isRtl) {
                      widget.onSwipePrevious?.call();
                    } else {
                      widget.onSwipeNext?.call();
                    }
                  } else if (velocity > 300) {
                    if (isRtl) {
                      widget.onSwipeNext?.call();
                    } else {
                      widget.onSwipePrevious?.call();
                    }
                  }
                },
          child: Container(
            color: widget.theme.backgroundColor,
            child: Column(
              children: [
                Container(
                  color: widget.theme.surfaceColor,
                  child: Row(
                    children: [
                      SizedBox(
                        width: timeGutterWidth,
                        height: _dayHeaderHeight,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _headerHorizontalController,
                          scrollDirection: Axis.horizontal,
                          physics: needsHorizontalScroll
                              ? const ClampingScrollPhysics()
                              : const NeverScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TimelineDayHeadersRow(
                                days: widget.days,
                                today: today,
                                columnWidth: columnWidth,
                                height: _dayHeaderHeight,
                                theme: widget.theme,
                                localeName: widget.localeName,
                                onClearSelection: widget.onClearSelection,
                                onDateTap: widget.onDateTap,
                              ),
                              if (hasAnyAllDay)
                                AllDayStrip(
                                  days: widget.days,
                                  columnWidth: columnWidth,
                                  allDayByDay: allDayByDay,
                                  theme: widget.theme,
                                  onEventTap: widget.onEventTap,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: widget.theme.gridLineColor,
                ),
                Expanded(
                  key: _viewportKey,
                  child: SingleChildScrollView(
                    key: const ValueKey<String>('timegrid_vertical_scroll'),
                    controller: _verticalController,
                    child: GestureDetector(
                      key: const ValueKey<String>('timegrid_empty_area'),
                      behavior: HitTestBehavior.translucent,
                      onTap: widget.onClearSelection,
                      child: SizedBox(
                        height: timelineHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TimelineGutter(
                              width: timeGutterWidth,
                              startHour: widget.startHour,
                              endHour: widget.endHour,
                              hourHeight: widget.hourHeight,
                              use24HourFormat: widget.use24HourFormat,
                              theme: widget.theme,
                              localeName: widget.localeName,
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                key: const ValueKey<String>(
                                  'timegrid_horizontal_scroll',
                                ),
                                controller: _gridHorizontalController,
                                scrollDirection: Axis.horizontal,
                                physics: needsHorizontalScroll
                                    ? const ClampingScrollPhysics()
                                    : const NeverScrollableScrollPhysics(),
                                child: SizedBox(
                                  width: totalColumnsWidth,
                                  height: timelineHeight,
                                  child: Stack(
                                    children: [
                                      TimelineGridLines(
                                        width: totalColumnsWidth,
                                        startHour: widget.startHour,
                                        endHour: widget.endHour,
                                        slotInterval: widget.slotInterval,
                                        hourHeight: widget.hourHeight,
                                        theme: widget.theme,
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < widget.days.length;
                                            i++
                                          )
                                            TimelineDayColumn(
                                              day: widget.days[i],
                                              dayIndex: i,
                                              days: widget.days,
                                              layoutItems:
                                                  _cachedLayoutByDay[widget
                                                      .days[i]] ??
                                                  const <EventLayoutItem>[],
                                              columnWidth: columnWidth,
                                              timelineHeight: timelineHeight,
                                              isToday: DateEngine.isSameDay(
                                                widget.days[i],
                                                today,
                                              ),
                                              theme: widget.theme,
                                              startHour: widget.startHour,
                                              endHour: widget.endHour,
                                              slotInterval: widget.slotInterval,
                                              snapInterval: widget.snapInterval,
                                              minEventDuration:
                                                  widget.minEventDuration,
                                              hourHeight: widget.hourHeight,
                                              use24HourFormat:
                                                  widget.use24HourFormat,
                                              showCurrentTimeIndicator: widget
                                                  .showCurrentTimeIndicator,
                                              enableDrag: widget.enableDrag,
                                              enableResize: widget.enableResize,
                                              enableCreate: widget.enableCreate,
                                              dragHandler: _dragHandler,
                                              resizeHandler: _resizeHandler,
                                              selectedEventId:
                                                  widget.selectedEventId,
                                              localeName: widget.localeName,
                                              eventBuilder: widget.eventBuilder,
                                              onEventTap: widget.onEventTap,
                                              onEventCreate:
                                                  widget.onEventCreate,
                                              onEventUpdate:
                                                  widget.onEventUpdate,
                                              onStateChanged: () =>
                                                  setState(() {}),
                                              onUpdateAutoScroll:
                                                  _updateAutoScroll,
                                              onStopAutoScroll:
                                                  _autoScroller.stop,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
