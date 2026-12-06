import 'package:material_ui/material_ui.dart';

import '../controller/time_grid_controller.dart';
import '../engine/date_engine.dart';
import '../engine/event_filter_engine.dart';
import '../models/time_grid_builders.dart';
import '../models/time_grid_event.dart';
import '../models/time_grid_view.dart';
import '../theme/time_grid_theme_data.dart';
import '../utils/locale_format_helper.dart';
import '../views/month_view.dart';
import '../views/time_grid_timeline_view.dart';
import 'calendar_header.dart';

/// A Google Calendar-inspired multi-view calendar and scheduling widget.
class TimeGridCalendar extends StatefulWidget {
  /// Creates a [TimeGridCalendar] widget.
  const TimeGridCalendar({
    super.key,
    required this.events,
    this.controller,
    this.initialDate,
    this.initialView = TimeGridView.week,
    this.theme,
    this.startHour = 0,
    this.endHour = 24,
    this.slotInterval = const Duration(minutes: 30),
    this.snapInterval = const Duration(minutes: 15),
    this.minEventDuration = const Duration(minutes: 15),
    this.hourHeight = 60.0,
    this.minColumnWidth = 120.0,
    this.firstDayOfWeek = DateTime.monday,
    this.use24HourFormat,
    this.locale,
    this.showCurrentTimeIndicator = true,
    this.showAllDaySection = true,
    this.enableDrag = true,
    this.enableResize = true,
    this.enableCreate = true,
    this.onEventTap,
    this.onEventCreate,
    this.onEventUpdate,
    this.onDateTap,
    this.onViewChanged,
    this.onDateChanged,
    this.onVisibleRangeChanged,
    this.eventBuilder,
    this.headerBuilder,
    this.dateCellBuilder,
    this.emptyStateBuilder,
  });

  /// Immutable list of events to display.
  final List<TimeGridEvent> events;

  /// Optional external controller; widget creates and disposes its own if null.
  final TimeGridController? controller;

  /// Initial date when [controller] is null (defaults to today).
  final DateTime? initialDate;

  /// Initial view mode when [controller] is null.
  final TimeGridView initialView;

  /// Custom theme overrides; falls back to Material 3 `Theme.of(context)`.
  final TimeGridThemeData? theme;

  /// First visible hour of the day timeline (`0..23`).
  final int startHour;

  /// Exclusive end hour of the day timeline (`1..24`, `endHour > startHour`).
  final int endHour;

  /// Visual grid subdivision interval and default duration for created events.
  final Duration slotInterval;

  /// Snapping increment used when dragging, resizing, or creating events.
  final Duration snapInterval;

  /// Minimum allowed duration when resizing an event.
  final Duration minEventDuration;

  /// Vertical pixel height of one hour in timed views.
  final double hourHeight;

  /// Minimum day column width before week view scrolls horizontally.
  final double minColumnWidth;

  /// First day of the week (`1..7`, `DateTime.monday..DateTime.sunday`).
  final int firstDayOfWeek;

  /// Forces 24h (`true`) or 12h (`false`); `null` defers to `MediaQuery`.
  final bool? use24HourFormat;

  /// Locale for date/time formatting; `null` defers to `Localizations`.
  ///
  /// For non-default locales, the host app must call
  /// `initializeDateFormatting` from `package:intl/date_symbol_data_local.dart`
  /// before rendering; otherwise formatting falls back safely to the default
  /// locale.
  final Locale? locale;

  /// Shows the current-time line in timed views when today is visible.
  final bool showCurrentTimeIndicator;

  /// Displays the all-day event strip above the hourly grid.
  final bool showAllDaySection;

  /// Enables drag-and-drop rescheduling when [onEventUpdate] is provided.
  final bool enableDrag;

  /// Enables top/bottom edge resizing when [onEventUpdate] is provided.
  final bool enableResize;

  /// Enables long-press empty-slot creation when [onEventCreate] is provided.
  final bool enableCreate;

  /// Called when the user taps an event (or presses Enter on a focused event).
  final void Function(TimeGridEvent event)? onEventTap;

  /// Called on empty-slot long-press with snapped `[start, end)` bounds.
  ///
  /// In [TimeGridView.month], long-pressing a date cell fires with a default
  /// start time of 09:00 (clamped to `startHour..endHour`) and duration
  /// `slotInterval` (at least `minEventDuration`).
  final void Function(DateTime start, DateTime end)? onEventCreate;

  /// Called on release after a drag move or edge resize.
  final void Function(TimeGridEvent oldEvent, TimeGridEvent newEvent)?
  onEventUpdate;

  /// Called when a date cell or day header is tapped.
  final void Function(DateTime date)? onDateTap;

  /// Called when the active [TimeGridView] changes.
  final void Function(TimeGridView view)? onViewChanged;

  /// Called when the selected date changes.
  final void Function(DateTime date)? onDateChanged;

  /// Called on mount and whenever the visible `[start, end)` range changes.
  final void Function(DateTime start, DateTime end)? onVisibleRangeChanged;

  /// Custom builder for event cards.
  final TimeGridEventBuilder? eventBuilder;

  /// Custom builder for the calendar navigation header.
  final TimeGridHeaderBuilder? headerBuilder;

  /// Custom builder for Month view date cells.
  final TimeGridDateCellBuilder? dateCellBuilder;

  /// Custom builder shown when the visible range has no events.
  final TimeGridEmptyStateBuilder? emptyStateBuilder;

  @override
  State<TimeGridCalendar> createState() => _TimeGridCalendarState();
}

class _TimeGridCalendarState extends State<TimeGridCalendar> {
  TimeGridController? _internalController;
  DateTime? _lastReportedDate;
  TimeGridView? _lastReportedView;
  ({DateTime start, DateTime end})? _lastReportedRange;
  String? _selectedEventId;

  TimeGridController get _controller =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    _assertUniqueIds(widget.events);
    if (widget.controller == null) {
      _internalController = TimeGridController(
        initialDate: widget.initialDate,
        initialView: widget.initialView,
      );
    }
    _controller.addListener(_onControllerChanged);
    _lastReportedDate = _controller.selectedDate;
    _lastReportedView = _controller.view;
    _scheduleVisibleRangeReport();
  }

  @override
  void didUpdateWidget(covariant TimeGridCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _assertUniqueIds(widget.events);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      _internalController?.removeListener(_onControllerChanged);

      if (widget.controller == null) {
        _internalController ??= TimeGridController(
          initialDate: widget.initialDate,
          initialView: widget.initialView,
        );
      } else {
        _internalController?.dispose();
        _internalController = null;
      }
      _controller.addListener(_onControllerChanged);
      _lastReportedDate = _controller.selectedDate;
      _lastReportedView = _controller.view;
      _scheduleVisibleRangeReport();
    } else if (oldWidget.firstDayOfWeek != widget.firstDayOfWeek) {
      _scheduleVisibleRangeReport();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _assertUniqueIds(List<TimeGridEvent> events) {
    assert(() {
      final seen = <String>{};
      for (final event in events) {
        if (!seen.add(event.id)) {
          throw FlutterError(
            'Duplicate TimeGridEvent id "${event.id}" passed to '
            'TimeGridCalendar. Every event must have a unique id.',
          );
        }
      }
      return true;
    }());
  }

  void _onControllerChanged() {
    final currentDate = _controller.selectedDate;
    final currentView = _controller.view;

    if (currentDate != _lastReportedDate) {
      _lastReportedDate = currentDate;
      widget.onDateChanged?.call(currentDate);
    }
    if (currentView != _lastReportedView) {
      _lastReportedView = currentView;
      widget.onViewChanged?.call(currentView);
    }

    _reportVisibleRangeIfChanged();
    if (mounted) {
      setState(() {});
    }
  }

  void _scheduleVisibleRangeReport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _reportVisibleRangeIfChanged();
      }
    });
  }

  void _reportVisibleRangeIfChanged() {
    final range = DateEngine.visibleRange(
      _controller.selectedDate,
      _controller.view,
      firstDayOfWeek: widget.firstDayOfWeek,
    );
    if (_lastReportedRange != range) {
      _lastReportedRange = range;
      widget.onVisibleRangeChanged?.call(range.start, range.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = TimeGridThemeData.fromTheme(Theme.of(context));
    final resolvedTheme = baseTheme.merge(widget.theme);
    final selectedDate = _controller.selectedDate;
    final view = _controller.view;
    final use24h =
        widget.use24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final rawLocaleTag = (widget.locale ?? Localizations.maybeLocaleOf(context))
        ?.toLanguageTag();
    final localeName = LocaleFormatHelper.resolveLocale(rawLocaleTag);

    final range = DateEngine.visibleRange(
      selectedDate,
      view,
      firstDayOfWeek: widget.firstDayOfWeek,
    );
    final visibleEvents = EventFilterEngine.eventsForRange(
      widget.events,
      range.start,
      range.end,
    );

    final header = widget.headerBuilder != null
        ? widget.headerBuilder!(
            context,
            selectedDate,
            view,
            _controller.previous,
            _controller.next,
            _controller.today,
          )
        : CalendarHeader(
            selectedDate: selectedDate,
            view: view,
            theme: resolvedTheme,
            onPrevious: _controller.previous,
            onNext: _controller.next,
            onToday: _controller.today,
            localeName: localeName,
          );

    return Column(
      children: [
        header,
        Expanded(
          child: visibleEvents.isEmpty && widget.emptyStateBuilder != null
              ? widget.emptyStateBuilder!(context, view, selectedDate)
              : _buildBody(
                  selectedDate,
                  view,
                  resolvedTheme,
                  use24h,
                  localeName,
                ),
        ),
      ],
    );
  }

  void _handleEventTap(TimeGridEvent event) {
    setState(() {
      _selectedEventId = event.id;
    });
    widget.onEventTap?.call(event);
  }

  void _clearSelection() {
    if (_selectedEventId == null) return;
    setState(() {
      _selectedEventId = null;
    });
  }

  Widget _buildBody(
    DateTime selectedDate,
    TimeGridView view,
    TimeGridThemeData theme,
    bool use24h,
    String? localeName,
  ) {
    final effectiveHourHeight = theme.hourHeight ?? widget.hourHeight;
    switch (view) {
      case TimeGridView.day:
        return TimeGridTimelineView(
          days: [selectedDate],
          events: widget.events,
          theme: theme,
          startHour: widget.startHour,
          endHour: widget.endHour,
          slotInterval: widget.slotInterval,
          snapInterval: widget.snapInterval,
          minEventDuration: widget.minEventDuration,
          hourHeight: effectiveHourHeight,
          minColumnWidth: widget.minColumnWidth,
          use24HourFormat: use24h,
          showCurrentTimeIndicator: widget.showCurrentTimeIndicator,
          showAllDaySection: widget.showAllDaySection,
          enableDrag: widget.enableDrag,
          enableResize: widget.enableResize,
          enableCreate: widget.enableCreate,
          selectedEventId: _selectedEventId,
          localeName: localeName,
          onEventTap: _handleEventTap,
          onEventCreate: widget.onEventCreate,
          onEventUpdate: widget.onEventUpdate,
          onClearSelection: _clearSelection,
          onDateTap: widget.onDateTap,
          onSwipeNext: _controller.next,
          onSwipePrevious: _controller.previous,
          eventBuilder: widget.eventBuilder,
        );
      case TimeGridView.threeDay:
        return TimeGridTimelineView(
          days: DateEngine.daysInThreeDay(selectedDate),
          events: widget.events,
          theme: theme,
          startHour: widget.startHour,
          endHour: widget.endHour,
          slotInterval: widget.slotInterval,
          snapInterval: widget.snapInterval,
          minEventDuration: widget.minEventDuration,
          hourHeight: effectiveHourHeight,
          minColumnWidth: widget.minColumnWidth,
          use24HourFormat: use24h,
          showCurrentTimeIndicator: widget.showCurrentTimeIndicator,
          showAllDaySection: widget.showAllDaySection,
          enableDrag: widget.enableDrag,
          enableResize: widget.enableResize,
          enableCreate: widget.enableCreate,
          selectedEventId: _selectedEventId,
          localeName: localeName,
          onEventTap: _handleEventTap,
          onEventCreate: widget.onEventCreate,
          onEventUpdate: widget.onEventUpdate,
          onClearSelection: _clearSelection,
          onDateTap: widget.onDateTap,
          onSwipeNext: _controller.next,
          onSwipePrevious: _controller.previous,
          eventBuilder: widget.eventBuilder,
        );
      case TimeGridView.week:
        return TimeGridTimelineView(
          days: DateEngine.daysInWeek(
            selectedDate,
            firstDayOfWeek: widget.firstDayOfWeek,
          ),
          events: widget.events,
          theme: theme,
          startHour: widget.startHour,
          endHour: widget.endHour,
          slotInterval: widget.slotInterval,
          snapInterval: widget.snapInterval,
          minEventDuration: widget.minEventDuration,
          hourHeight: effectiveHourHeight,
          minColumnWidth: widget.minColumnWidth,
          use24HourFormat: use24h,
          showCurrentTimeIndicator: widget.showCurrentTimeIndicator,
          showAllDaySection: widget.showAllDaySection,
          enableDrag: widget.enableDrag,
          enableResize: widget.enableResize,
          enableCreate: widget.enableCreate,
          selectedEventId: _selectedEventId,
          localeName: localeName,
          onEventTap: _handleEventTap,
          onEventCreate: widget.onEventCreate,
          onEventUpdate: widget.onEventUpdate,
          onClearSelection: _clearSelection,
          onDateTap: widget.onDateTap,
          onSwipeNext: _controller.next,
          onSwipePrevious: _controller.previous,
          eventBuilder: widget.eventBuilder,
        );
      case TimeGridView.month:
        return MonthView(
          selectedDate: selectedDate,
          events: widget.events,
          theme: theme,
          firstDayOfWeek: widget.firstDayOfWeek,
          startHour: widget.startHour,
          endHour: widget.endHour,
          slotInterval: widget.slotInterval,
          minEventDuration: widget.minEventDuration,
          enableCreate: widget.enableCreate,
          localeName: localeName,
          onEventTap: _handleEventTap,
          onDateTap: widget.onDateTap,
          onEventCreate: widget.onEventCreate,
          onSwipeNext: _controller.next,
          onSwipePrevious: _controller.previous,
          dateCellBuilder: widget.dateCellBuilder,
        );
    }
  }
}
