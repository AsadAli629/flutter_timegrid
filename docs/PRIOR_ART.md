# Prior Art Research — `flutter_timegrid`

*Researched via live pub.dev API metadata and web search on 2026-12-06.*

## Comparison Table

| Package | Views | Drag / Resize | Overlap Layout | Theming | License | Maintenance Status (pub.dev latest) | Direct Dependencies |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **`calendar_view`** | Day, Week, Month | Limited/manual via controller & builders (not full native drag+resize across all views) | Built-in `EventArranger` / `MergeEventArranger` | Per-view style classes & builders | MIT | Active (`2.0.0`, published `2026-03-17`) | `flutter` |
| **`kalender`** | Day, Multi-day, Month, Schedule | Native drag-and-drop rescheduling & edge resizing + snapping + zoom | Built-in overlap layout | Custom components & style configuration | MIT | Active (`0.34.0`, published `2026-11-17`) | `flutter`, `intl`, `meta`, `clock`, `timezone`, `collection`, `linked_pageview`, `universal_platform`, `scrollable_positioned_list` |
| **`syncfusion_flutter_calendar`** | Day, Week, WorkWeek, Month, Schedule, Timeline (Day/Week/WorkWeek/Month) | Drag-and-drop (Month drag not supported on mobile); resize (officially Desktop & Web) | Built-in side-by-side / stacked + all-day panel | `CalendarTheme` + view/slot settings + builders | Commercial / Free Community License | Active (`35.2.15`, published `2026-12-01`) | `flutter`, `intl`, `timezone`, `material_ui`, `flutter_localizations`, `syncfusion_flutter_core`, `syncfusion_localizations`, `syncfusion_flutter_datepicker` |
| **`flutter_week_view`** | Day, Week | `DragAndDropOptions` (drag) & `ResizeEventOptions` (bottom edge resize) | Built-in side-by-side / stacked overlap layout | Style classes (`DayViewStyle`, `HourMinuteStyle`, etc.) & builders | MIT | Active (`1.4.5`, published `2025-12-17`) | `flutter` |
| **`table_calendar`** | Month, Two-Weeks, Week (date grid, no hourly time-grid) | Horizontal swipe only; no event drag/resize | N/A (marker-based date cells, not time-slot blocks) | `CalendarStyle`, `HeaderStyle`, `CalendarBuilders` | Apache-2.0 | Active (`3.3.0`, published `2026-10-01`) | `flutter`, `intl`, `simple_gesture_detector` |
| **`timetable`** | Day, Week, Multi-date | Drag & resize supported via draggable event & geometry APIs | Built-in overlap layout | Theme/style & builder callbacks | Apache-2.0 | Unmaintained (`0.2.9`, published `2020-10-26`, Dart `<3.0.0`) | `flutter`, `meta`, `dartx`, `rxdart`, `pedantic`, `collection`, `time_machine`, `black_hole_flutter` |
| **`infinite_calendar_view`** | Planner (1/3/multi-day/week), Month, List/Agenda | Drag-and-drop, interactive slot selection, resize, pinch-to-zoom | Custom `EventsArranger` placement algorithms | Flutter `ThemeData` (Light/Dark) + RTL + extensive configuration | MIT | Active (`2.15.0`, published `2026-11-25`) | `flutter` |

## What `flutter_timegrid` Does Differently

1. **Pure-Dart core engines with minimal runtime dependencies:** Only `flutter`, `intl`, and `material_ui` at runtime. Date math, event filtering, and overlap layout live in pure Dart (`DateEngine`, `EventFilterEngine`, `EventLayoutEngine`) with no widget imports, making them fast and trivially unit-testable.
2. **Strict immutable callback contract:** `flutter_timegrid` never mutates the host application's event list. Dragging, resizing, and slot creation propose new values via callbacks (`onEventUpdate`, `onEventCreate`), leaving state ownership cleanly in the host app.
3. **Predictable wall-clock local `DateTime` semantics:** No hidden timezone conversions or heavy `timezone` database dependencies; clear, documented behavior for DST transitions and multi-day/cross-midnight splitting.
4. **Unified touch, mouse, and keyboard gesture policy:** Long-press drag and 44 dp touch resize handles on mobile without hijacking scroll; direct body drag, edge resize, and hover cursors on mouse/trackpad; arrow-key move, Shift+arrow resize, Enter tap, and Escape cancel on desktop keyboards.
5. **Permissive MIT license & Material 3 + Accessibility out of the box:** No commercial licensing gates, with Material 3 light/dark `TimeGridThemeData`, RTL layout support, and `Semantics` labels built in from the start.
