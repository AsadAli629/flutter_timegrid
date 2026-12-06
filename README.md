# flutter_timegrid

**One calendar. Multiple views. Complete control.**

`flutter_timegrid` is a production-quality **flutter calendar** and **scheduler** package featuring day, 3-day, **week view**, and month layouts with **drag and drop** rescheduling, edge resizing, overlapping-event layout, and Material 3 theming.

## Features

- **Four views:** Day, Three-Day, Week, and Month views driven by a single `TimeGridCalendar` and `TimeGridController`.
- **Pure-Dart core engines:** Date math (`DateEngine`), event filtering/splitting (`EventFilterEngine`), and overlap column layout (`EventLayoutEngine`) have zero Flutter widget imports.
- **Immutable callback contract:** `flutter_timegrid` never mutates your event list; `onEventCreate`, `onEventUpdate(oldEvent, newEvent)`, `onEventTap`, and `onDateTap` propose updates to your state.
- **Unified gesture policy:**
  - **Touch:** Long-press to drag without hijacking vertical scroll; 44 dp resize handles appear when an event is selected.
  - **Mouse & trackpad:** Click-drag event body to move, drag top/bottom edge to resize, with hover cursors (`grab`, `resizeUpDown`).
  - **Keyboard (desktop):** Arrow keys move by `snapInterval`, `Shift + Arrow` resizes, `Enter` activates `onEventTap`, `Escape` cancels an active drag.
- **Theming & contrast:** Material 3 light/dark defaults via `TimeGridThemeData.fromTheme(ThemeData)` and automatic luminance-based text contrast for custom `TimeGridEvent.color` values.
- **Localization & RTL:** Locale-aware formatting via `intl` (12h/24h, configurable `firstDayOfWeek`) and full `Directionality.rtl` mirroring.
- **Accessibility:** `Semantics` labels on events, date cells, and header controls; visible focus borders; `2.0x` text scaling support; and `MediaQuery.disableAnimations` support.

## Platforms & Requirements

- **Platforms:** Android, iOS, Web (WASM-compatible, no `dart:html` or `dart:io`), Windows, macOS, Linux.
- **SDK floor:** Flutter `>=3.47.0`, Dart `^3.13.0` (tested on Flutter `3.50.0`, Dart `3.14.0`).
- **Runtime dependencies:** `flutter`, `material_ui`, and `intl`.
  > **Note on `material_ui`:** Flutter `>=3.47.0` deprecated `package:flutter/material.dart` in favor of `package:material_ui/material_ui.dart`, which is why `material_ui` is a direct dependency.

## Installation

*(Version `^0.1.0` below is shown as an example until published to pub.dev.)*

```yaml
dependencies:
  flutter_timegrid: ^0.1.0
```

```dart
import 'package:flutter_timegrid/flutter_timegrid.dart';
```

## Screenshots

| Light Mode | Dark Mode |
| --- | --- |
| ![Day view in light mode](doc/images/day_light.png)<br>Day view with an all-day banner, overlapping timed events, and selection resize handles. | ![Day view in dark mode](doc/images/day_dark.png)<br>Day view in dark mode with matching Material 3 surface styling. |
| ![Three-day view in light mode](doc/images/three_day_light.png)<br>Three-day view showing multi-day all-day events and side-by-side overlaps. | ![Three-day view in dark mode](doc/images/three_day_dark.png)<br>Three-day view in dark mode across Sunday through Tuesday. |
| ![Week view in light mode](doc/images/week_light.png)<br>Week view with seven day columns, all-day spans, and overlapping events. | ![Week view in dark mode](doc/images/week_dark.png)<br>Week view in dark mode with automatic luminance-based event text contrast. |
| ![Month view in light mode](doc/images/month_light.png)<br>Month view displaying full-month week rows and compact event chips. | ![Month view in dark mode](doc/images/month_dark.png)<br>Month view in dark mode with highlighted selected day. |

## Usage

### Day View

```dart
TimeGridCalendar(
  initialView: TimeGridView.day,
  initialDate: DateTime(2026, 12, 6),
  events: events,
  onEventTap: (event) => debugPrint(event.title),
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
  onEventTap: (event) => debugPrint(event.title),
)
```

## Event Model (`TimeGridEvent`)

`TimeGridEvent` is immutable and validates bounds at construction:
- **Timed events (`isAllDay: false`):** `end` must be strictly after `start` (throws `ArgumentError` otherwise).
- **All-day events (`isAllDay: true`):** `start` and `end` are normalized to local midnight with `end` exclusive and after `start`.
- **Unique IDs:** Every event in `events` must have a unique `id` (checked via `assert` in debug mode).

```dart
final event = TimeGridEvent(
  id: 'standup-1',
  title: 'Daily Standup',
  start: DateTime(2026, 12, 6, 9, 0),
  end: DateTime(2026, 12, 6, 9, 30),
  location: 'Room 3A',
  metadata: const {'team': 'mobile'},
);
```

## Controller (`TimeGridController`)

`controller` is optional on `TimeGridCalendar` (if omitted, the widget creates and disposes its own). Provide one when you want programmatic navigation:

```dart
final controller = TimeGridController(
  initialDate: DateTime(2026, 12, 6),
  initialView: TimeGridView.week,
);

controller.next();
controller.previous();
controller.today();
controller.setView(TimeGridView.month);
controller.goToDate(DateTime(2026, 12, 25));
```

## Creation, Drag, and Resize

`flutter_timegrid` never mutates your event list. Replace or append events in `onEventCreate` and `onEventUpdate`:

```dart
TimeGridCalendar(
  controller: controller,
  events: events,
  snapInterval: const Duration(minutes: 15),
  minEventDuration: const Duration(minutes: 15),
  onEventCreate: (start, end) {
    setState(() {
      events = [
        ...events,
        TimeGridEvent(
          id: 'new-${events.length}',
          title: 'New Event',
          start: start,
          end: end,
        ),
      ];
    });
  },
  onEventUpdate: (oldEvent, newEvent) {
    setState(() {
      events = [
        for (final e in events)
          if (e.id == oldEvent.id) newEvent else e,
      ];
    });
  },
)
```

> **Note:** All-day events and cross-midnight/multi-day timed events are tap-only (`onEventTap`) and are not dragged or resized. In Month view, long-pressing a date cell fires `onEventCreate` with a default `09:00` start (clamped to `startHour..endHour`) and `slotInterval` duration.

## Builders

Customize any surface with `eventBuilder`, `headerBuilder`, `dateCellBuilder`, and `emptyStateBuilder`:

```dart
TimeGridCalendar(
  events: events,
  eventBuilder: (context, event, size, isSelected, isDragging) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: event.color ?? Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: Text(event.title)),
    );
  },
)
```

## Theming & Dark Mode

`TimeGridCalendar` automatically adapts to `Theme.of(context)` (Material 3 light and dark). Override specific tokens via `TimeGridThemeData`:

```dart
TimeGridCalendar(
  events: events,
  theme: const TimeGridThemeData(
    eventSpacing: 2.0,
    timeLabelWidth: 64.0,
    hourHeight: 72.0,
    eventBorderRadius: BorderRadius.all(Radius.circular(8)),
  ),
)
```

## Localization & RTL

Date and time labels use `intl` (`widget.locale` or ambient `Localizations.localeOf(context)`). For non-default locales, initialize `intl` date symbols before rendering:

```dart
await initializeDateFormatting('de');
```

If a locale's symbols are not initialized, `flutter_timegrid` falls back safely to the default locale instead of throwing. Layouts mirror automatically under `Directionality(textDirection: TextDirection.rtl)`.

## Configuration Reference

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `events` | `List<TimeGridEvent>` | *required* | Immutable list of events to display. |
| `controller` | `TimeGridController?` | `null` | Optional external navigation/view controller. |
| `initialDate` | `DateTime?` | `null` | Initial date when `controller` is omitted. |
| `initialView` | `TimeGridView` | `TimeGridView.week` | Initial view when `controller` is omitted. |
| `theme` | `TimeGridThemeData?` | `null` | Custom theme overrides. |
| `startHour` / `endHour` | `int` | `0` / `24` | Visible timeline hour bounds. |
| `slotInterval` | `Duration` | `30 min` | Grid subdivision and default created duration. |
| `snapInterval` | `Duration` | `15 min` | Drag, resize, and creation snap increment. |
| `minEventDuration` | `Duration` | `15 min` | Minimum duration when resizing. |
| `hourHeight` | `double` | `60.0` | Vertical pixels per hour. |
| `minColumnWidth` | `double` | `120.0` | Minimum column width before horizontal scroll activates. |
| `firstDayOfWeek` | `int` | `DateTime.monday` | First weekday (`1..7`). |
| `use24HourFormat` | `bool?` | `null` | Forces 24h/12h; `null` defers to `MediaQuery`. |
| `locale` | `Locale?` | `null` | Formatting locale; `null` defers to `Localizations`. |
| `enableDrag` / `enableResize` / `enableCreate` | `bool` | `true` | Toggles drag, resize, and empty-slot creation. |
| `onVisibleRangeChanged` | `void Function(DateTime, DateTime)?` | `null` | Fired post-frame when the visible `[start, end)` range changes. |

## How It Compares

| Package | Views | Drag / Resize | Runtime Dependencies | License |
| --- | --- | --- | --- | --- |
| **`flutter_timegrid`** | Day, 3-Day, Week, Month | Touch long-press + 44 dp handles, mouse, keyboard | `flutter`, `material_ui`, `intl` | MIT |
| `calendar_view` | Day, Week, Month | Manual via controller/builders | `flutter` | MIT |
| `kalender` | Day, Multi-day, Month, Schedule | Native drag, resize, zoom | `flutter`, `intl`, `timezone`, `clock`, +5 others | MIT |
| `flutter_week_view` | Day, Week | `DragAndDropOptions`, bottom resize | `flutter` | MIT |
| `table_calendar` | Month, 2-Week, Week (date grid) | Swipe only (no time-slot drag/resize) | `flutter`, `intl`, `simple_gesture_detector` | Apache-2.0 |
| `syncfusion_flutter_calendar` | 9 views | Drag & resize (with platform limits) | `flutter`, `intl`, `timezone`, Syncfusion core | Commercial / Community |

## Running the Example

```bash
cd example
flutter pub get
flutter run -d chrome    # Web
flutter run -d windows   # Windows desktop
```

## Testing

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --exclude-tags golden
```

## Performance

- **Visible-range filtering & per-day layout caching:** `TimeGridTimelineView` filters `events` to the visible date range once and caches per-day `EventLayoutEngine` results across vertical scrolls and rebuilds with the same `events` list.
- **Measured on one `windows_x64` machine (Flutter `3.50.0`, Dart `3.14.0`):**
  - `EventLayoutEngine` 1,000-event spread layout: ~6–10 ms (`maxColumns=46`)
  - `EventLayoutEngine` 1,000-event 2-hour heavy overlap: ~6–11 ms (`maxColumns=498`)
  - Debug-mode `flutter test` Week view with 1,000 events (`builtCards=1000/1000`): `build = 2,876 ms`, `scroll = 98 ms`
- **Not measured:** Profile-mode frame timing on a physical mobile device has not been measured.

## Limitations & Date/Time Behavior

- **Local wall-clock `DateTime` only:** Named IANA time zones are not supported; no silent timezone conversion is performed.
- **DST transitions:** On DST transition days, the timeline is drawn as 24 uniform hour rows and events are positioned by wall-clock time (calendar-day math uses `DateEngine` to avoid `Duration(days:)` drift).
- **Horizontally scrolling Week view:** When columns are narrower than `minColumnWidth`, horizontal swipe navigation is disabled so horizontal scrolling is not hijacked; use the header controls to navigate.

## Contributing & License

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).
Licensed under the MIT License ([LICENSE](LICENSE)).
Repository: <https://github.com/AsadAli629/flutter_timegrid>
