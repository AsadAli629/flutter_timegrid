# Public API Design — `flutter_timegrid`

All public symbols are exported exclusively through `package:flutter_timegrid/flutter_timegrid.dart`.
This document contains **Dart signatures only** (no implementation bodies) and serves as the API contract prior to Milestone 1.

---

## 1. Enums & Models

### `TimeGridView`

```dart
enum TimeGridView {
  day,
  threeDay,
  week,
  month,
}
```

### `TimeGridEvent`

Immutable event model using local wall-clock `DateTime` values.
- Timed events (`isAllDay == false`): requires `end.isAfter(start)` (throws `ArgumentError` otherwise).
- All-day events (`isAllDay == true`): date-only semantics; `start` and `end` are normalized to local midnight, with `end` exclusive and `end.isAfter(start)`.

**Duplicate Event ID Policy:**
- Every `TimeGridEvent` in the `events` list passed to `TimeGridCalendar` must have a unique `id`.
- In debug mode, passing duplicate `id` values triggers an `assert` failure with a descriptive message.
- In release mode, `TimeGridCalendar` will not crash: layout and rendering proceed deterministically, and `onEventUpdate(oldEvent, newEvent)` always passes the exact `oldEvent` reference that was interacted with.

```dart
@immutable
class TimeGridEvent {
  TimeGridEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.isAllDay = false,
    this.color,
    this.location,
    this.description,
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final bool isAllDay;
  final Color? color;
  final String? location;
  final String? description;
  final Map<String, Object?> metadata;

  Duration get duration;

  TimeGridEvent copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    bool? isAllDay,
    Color? color,
    String? location,
    String? description,
    Map<String, Object?>? metadata,
  });

  @override
  bool operator ==(Object other);

  @override
  int get hashCode;
}
```

---

## 2. Controller

### `TimeGridController`

`controller` is **optional** on `TimeGridCalendar`. If no `TimeGridController` is provided, `TimeGridCalendar` creates, owns, and disposes its own internal controller initialized with `initialDate` and `initialView`.

```dart
class TimeGridController extends ChangeNotifier {
  TimeGridController({
    DateTime? initialDate,
    TimeGridView initialView = TimeGridView.week,
  });

  DateTime get selectedDate;
  TimeGridView get view;

  void goToDate(DateTime date);
  void setView(TimeGridView view);
  void next();
  void previous();
  void today();

  @override
  void dispose();
}
```

---

## 3. Builder Typedefs

```dart
typedef TimeGridEventBuilder = Widget Function(
  BuildContext context,
  TimeGridEvent event,
  Size size,
  bool isSelected,
  bool isDragging,
);

typedef TimeGridHeaderBuilder = Widget Function(
  BuildContext context,
  DateTime selectedDate,
  TimeGridView view,
  VoidCallback onPrevious,
  VoidCallback onNext,
  VoidCallback onToday,
);

typedef TimeGridDateCellBuilder = Widget Function(
  BuildContext context,
  DateTime date,
  List<TimeGridEvent> events,
  bool isCurrentMonth,
  bool isToday,
  bool isSelected,
);

typedef TimeGridEmptyStateBuilder = Widget Function(
  BuildContext context,
  TimeGridView view,
  DateTime selectedDate,
);
```

---

## 4. Theme

### `TimeGridThemeData`

> **Post-Approval Additions (Milestone 5):** Added `primaryColor`, `headerBackgroundColor`, `eventSpacing`, `timeLabelWidth`, and `hourHeight` (when non-null, overrides `TimeGridCalendar.hourHeight`).

```dart
@immutable
class TimeGridThemeData {
  const TimeGridThemeData({
    this.primaryColor,
    this.backgroundColor,
    this.surfaceColor,
    this.headerBackgroundColor,
    this.gridLineColor,
    this.halfHourLineColor,
    this.todayHighlightColor,
    this.currentTimeIndicatorColor,
    this.selectionColor,
    this.dragGhostColor,
    this.eventDefaultColor,
    this.eventSpacing = 1.0,
    this.timeLabelWidth = 56.0,
    this.hourHeight,
    this.eventBorderRadius = const BorderRadius.all(Radius.circular(6)),
    this.headerTextStyle,
    this.dayHeaderTextStyle,
    this.timeLabelTextStyle,
    this.eventTitleTextStyle,
    this.eventSubtitleTextStyle,
  });

  factory TimeGridThemeData.fromTheme(ThemeData theme);

  final Color? primaryColor;
  final Color? backgroundColor;
  final Color? surfaceColor;
  final Color? headerBackgroundColor;
  final Color? gridLineColor;
  final Color? halfHourLineColor;
  final Color? todayHighlightColor;
  final Color? currentTimeIndicatorColor;
  final Color? selectionColor;
  final Color? dragGhostColor;
  final Color? eventDefaultColor;
  final double eventSpacing;
  final double timeLabelWidth;
  final double? hourHeight;
  final BorderRadius eventBorderRadius;
  final TextStyle? headerTextStyle;
  final TextStyle? dayHeaderTextStyle;
  final TextStyle? timeLabelTextStyle;
  final TextStyle? eventTitleTextStyle;
  final TextStyle? eventSubtitleTextStyle;

  TimeGridThemeData copyWith({
    Color? backgroundColor,
    Color? surfaceColor,
    Color? gridLineColor,
    Color? halfHourLineColor,
    Color? todayHighlightColor,
    Color? currentTimeIndicatorColor,
    Color? selectionColor,
    Color? dragGhostColor,
    Color? eventDefaultColor,
    BorderRadius? eventBorderRadius,
    TextStyle? headerTextStyle,
    TextStyle? dayHeaderTextStyle,
    TextStyle? timeLabelTextStyle,
    TextStyle? eventTitleTextStyle,
    TextStyle? eventSubtitleTextStyle,
  });

  @override
  bool operator ==(Object other);

  @override
  int get hashCode;
}
```

---

## 5. Main Widget

### `TimeGridCalendar` Signature

```dart
class TimeGridCalendar extends StatefulWidget {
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

  final List<TimeGridEvent> events;
  final TimeGridController? controller;
  final DateTime? initialDate;
  final TimeGridView initialView;
  final TimeGridThemeData? theme;

  final int startHour;
  final int endHour;
  final Duration slotInterval;
  final Duration snapInterval;
  final Duration minEventDuration;
  final double hourHeight;
  final double minColumnWidth;
  final int firstDayOfWeek;
  final bool? use24HourFormat;
  final Locale? locale;

  final bool showCurrentTimeIndicator;
  final bool showAllDaySection;
  final bool enableDrag;
  final bool enableResize;
  final bool enableCreate;

  final void Function(TimeGridEvent event)? onEventTap;
  final void Function(DateTime start, DateTime end)? onEventCreate;
  final void Function(TimeGridEvent oldEvent, TimeGridEvent newEvent)? onEventUpdate;
  final void Function(DateTime date)? onDateTap;
  final void Function(TimeGridView view)? onViewChanged;
  final void Function(DateTime date)? onDateChanged;
  final void Function(DateTime start, DateTime end)? onVisibleRangeChanged;

  final TimeGridEventBuilder? eventBuilder;
  final TimeGridHeaderBuilder? headerBuilder;
  final TimeGridDateCellBuilder? dateCellBuilder;
  final TimeGridEmptyStateBuilder? emptyStateBuilder;

  @override
  State<TimeGridCalendar> createState();
}
```

### `TimeGridCalendar` Configuration Parameters

| Name | Type | Default | Purpose |
| --- | --- | --- | --- |
| `key` | `Key?` | `null` | Standard Flutter widget key. |
| `events` | `List<TimeGridEvent>` | *required* | Immutable list of events to display. |
| `controller` | `TimeGridController?` | `null` | Optional external controller; widget creates and disposes its own if omitted. |
| `initialDate` | `DateTime?` | `null` | Initial date when `controller` is `null` (defaults to today). |
| `initialView` | `TimeGridView` | `TimeGridView.week` | Initial view mode when `controller` is `null`. |
| `theme` | `TimeGridThemeData?` | `null` | Custom theme overrides; falls back to Material 3 `Theme.of(context)`. |
| `startHour` | `int` | `0` | First visible hour of the day timeline (`0..23`). |
| `endHour` | `int` | `24` | Exclusive end hour of the day timeline (`1..24`, `endHour > startHour`). |
| `slotInterval` | `Duration` | `Duration(minutes: 30)` | Visual grid subdivision interval and default duration for created events. |
| `snapInterval` | `Duration` | `Duration(minutes: 15)` | Snapping increment used when dragging, resizing, or creating events. |
| `minEventDuration` | `Duration` | `Duration(minutes: 15)` | Minimum allowed duration when resizing an event. |
| `hourHeight` | `double` | `60.0` | Vertical pixel height of one hour in timed views. |
| `minColumnWidth` | `double` | `120.0` | Minimum day column width before week view scrolls horizontally. |
| `firstDayOfWeek` | `int` | `DateTime.monday` | First day of the week (`1..7`, `DateTime.monday..DateTime.sunday`). |
| `use24HourFormat` | `bool?` | `null` | Forces 24h (`true`) or 12h (`false`); `null` defers to `MediaQuery.alwaysUse24HourFormatOf`. |
| `locale` | `Locale?` | `null` | Locale for date/time formatting; `null` defers to `Localizations.localeOf`. |
| `showCurrentTimeIndicator` | `bool` | `true` | Shows the current-time line in timed views when today is visible. |
| `showAllDaySection` | `bool` | `true` | Displays the all-day event strip above the hourly grid. |
| `enableDrag` | `bool` | `true` | Enables drag-and-drop rescheduling when `onEventUpdate` is provided. |
| `enableResize` | `bool` | `true` | Enables top/bottom edge resizing when `onEventUpdate` is provided. |
| `enableCreate` | `bool` | `true` | Enables long-press empty-slot creation when `onEventCreate` is provided. |
| `onEventTap` | `void Function(TimeGridEvent event)?` | `null` | Called when the user taps an event (or presses Enter on a focused event). |
| `onEventCreate` | `void Function(DateTime start, DateTime end)?` | `null` | Called on empty-slot long-press with snapped `[start, end)` bounds. |
| `onEventUpdate` | `void Function(TimeGridEvent oldEvent, TimeGridEvent newEvent)?` | `null` | Called on release after a drag move or edge resize. |
| `onDateTap` | `void Function(DateTime date)?` | `null` | Called when a date cell or day header is tapped. |
| `onViewChanged` | `void Function(TimeGridView view)?` | `null` | Called when the active `TimeGridView` changes. |
| `onDateChanged` | `void Function(DateTime date)?` | `null` | Called when `selectedDate` changes. |
| `onVisibleRangeChanged` | `void Function(DateTime start, DateTime end)?` | `null` | Called on mount and whenever the visible `[start, end)` local-midnight date range changes so hosts can lazy-load events. |
| `eventBuilder` | `TimeGridEventBuilder?` | `null` | Custom builder for event cards (`context, event, size, isSelected, isDragging`). |
| `headerBuilder` | `TimeGridHeaderBuilder?` | `null` | Custom builder for the calendar navigation header. |
| `dateCellBuilder` | `TimeGridDateCellBuilder?` | `null` | Custom builder for Month view date cells. |
| `emptyStateBuilder` | `TimeGridEmptyStateBuilder?` | `null` | Custom builder shown when the visible range has no events. |

---

## 6. Callback Contract (Create, Move, Resize)

`flutter_timegrid` **never mutates** the host application's `events` list. All mutations are proposed to the host via callbacks:

1. **Create (`onEventCreate(DateTime start, DateTime end)`)**:
   - Triggered when `enableCreate` is `true` and the user long-presses an empty time slot.
   - `start` is snapped to `snapInterval`; `end` defaults to `start + slotInterval` (at least `minEventDuration`), clamped to the visible day timeline.
   - The host app creates a new `TimeGridEvent` and passes an updated `events` list into `TimeGridCalendar`.
2. **Move (`onEventUpdate(TimeGridEvent oldEvent, TimeGridEvent newEvent)`)**:
   - Triggered on release after dragging an event (touch long-press drag, mouse body drag, or desktop keyboard arrow move) when `enableDrag` is `true`.
   - While dragging, a live preview ghost is shown; `Escape` or cancelling restores `oldEvent` without firing the callback.
   - `newEvent` is produced via `oldEvent.copyWith(start: snappedStart, end: snappedStart.add(oldEvent.duration))`, preserving `id`, `title`, `metadata`, etc., and clamped to the visible timeline.
   - Only fires if `newEvent.start != oldEvent.start || newEvent.end != oldEvent.end`.
3. **Resize (`onEventUpdate(TimeGridEvent oldEvent, TimeGridEvent newEvent)`)**:
   - Triggered on release after resizing an event's top or bottom edge (touch handle after selection/long-press, mouse edge drag, or desktop `Shift + Arrow`) when `enableResize` is `true`.
   - `newEvent` has its `start` or `end` snapped to `snapInterval`, enforced to at least `minEventDuration`, and clamped to the visible timeline.
   - Only fires if `newEvent.start != oldEvent.start || newEvent.end != oldEvent.end`.
4. **Visible Range (`onVisibleRangeChanged(DateTime start, DateTime end)`)**:
   - Fired after initial layout and whenever navigation or view changes alter the visible range.
   - `start` is the inclusive local midnight of the first visible day; `end` is the exclusive local midnight after the last visible day.

---

## 7. Usage Snippets

### Day View

```dart
TimeGridCalendar(
  initialView: TimeGridView.day,
  initialDate: DateTime(2026, 12, 6),
  events: events,
  onEventTap: (event) => showEventDetails(event),
)
```

### Three-Day View

```dart
TimeGridCalendar(
  initialView: TimeGridView.threeDay,
  events: events,
  startHour: 7,
  endHour: 21,
)
```

### Week View

```dart
TimeGridCalendar(
  initialView: TimeGridView.week,
  events: events,
  firstDayOfWeek: DateTime.monday,
  minColumnWidth: 120,
)
```

### Month View

```dart
TimeGridCalendar(
  initialView: TimeGridView.month,
  events: events,
  onDateTap: (date) => controller.goToDate(date),
  onEventTap: (event) => showEventDetails(event),
)
```

### Full Drag-and-Update Flow (Host State Ownership)

```dart
class _CalendarPageState extends State<CalendarPage> {
  final TimeGridController _controller = TimeGridController(
    initialView: TimeGridView.week,
  );

  List<TimeGridEvent> _events = [
    TimeGridEvent(
      id: '1',
      title: 'Design Review',
      start: DateTime(2026, 12, 7, 10, 0),
      end: DateTime(2026, 12, 7, 11, 0),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TimeGridCalendar(
      controller: _controller,
      events: _events,
      onEventUpdate: (oldEvent, newEvent) {
        setState(() {
          _events = [
            for (final e in _events)
              if (e.id == oldEvent.id) newEvent else e,
          ];
        });
      },
    );
  }
}
```

---

## 8. Resolved Design Decisions

1. **Single `onEventUpdate(oldEvent, newEvent)` vs. separate move/resize callbacks — Decided:**
   - Use a single `onEventUpdate(TimeGridEvent oldEvent, TimeGridEvent newEvent)` callback for both drag-move and edge-resize, keeping host state updates uniform and the widget API minimal.
2. **All-day event drag/resize scope — Decided:**
   - `enableDrag` and `enableResize` apply to timed events in the hourly grid (`day`, `threeDay`, `week`). All-day events are tap-only (`onEventTap`) to avoid ambiguous cross-band interactions.
3. **`TimeGridEventBuilder` signature — Decided:**
   - Pass `(BuildContext context, TimeGridEvent event, Size size, bool isSelected, bool isDragging)` so custom builders have exact layout dimensions and interaction state without needing `LayoutBuilder`.
4. **`firstDayOfWeek` placement — Decided:**
   - Lives on `TimeGridCalendar` (default `DateTime.monday`). `TimeGridController` tracks only `selectedDate` and `view`.

---

## 9. Non-Goals

The following are explicitly out of scope for `flutter_timegrid`:
- **Recurrence / RRULE expansion:** Hosts expand recurring series into concrete `TimeGridEvent` instances before passing them in.
- **Named time zones (IANA / tzdata):** All `DateTime` values are treated as local wall-clock times; no silent timezone conversion is performed.
- **Built-in delete or edit UI:** No bundled delete buttons, confirmation sheets, or event forms; hosts handle those via `onEventTap` / `onEventCreate`.
- **Backend or persistence:** No local database, sync engine, or network integration.

---

## 10. What is intentionally NOT in the public API

- **Internal engines (`DateEngine`, `EventFilterEngine`, `EventLayoutEngine`) and layout segment models:** Kept in `lib/src/engine/` so layout algorithms and data structures can evolve without breaking semver.
- **Internal gesture recognizers, drag-ghost state, and auto-scroll controllers:** Kept in `lib/src/gestures/` and `lib/src/widgets/`.
- **Individual view widgets (`DayView`, `WeekView`, `ThreeDayView`, `MonthView`):** Kept internal under `lib/src/views/` and composed through `TimeGridCalendar` + `TimeGridView` so state, theming, and controller syncing stay unified.
