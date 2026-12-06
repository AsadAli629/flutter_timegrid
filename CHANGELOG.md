# Changelog

All notable changes to this project will be documented in this file.

## Unreleased

- Initial `flutter_timegrid` release candidate (`0.1.0`):
  - `TimeGridCalendar`, `TimeGridController`, `TimeGridEvent`, `TimeGridView`, and `TimeGridThemeData`.
  - Pure-Dart `DateEngine`, `EventFilterEngine`, and `EventLayoutEngine` with connected-cluster overlap layout and cross-midnight splitting.
  - Day, Three-Day, Week, and Month views with shared timeline, all-day strip, current-time indicator, and horizontal/vertical scrolling.
  - Touch long-press drag, 44 dp touch resize handles, mouse/trackpad drag & edge resize with hover cursors, desktop keyboard navigation/resizing, snapping, and edge auto-scroll.
  - Custom builders (`eventBuilder`, `headerBuilder`, `dateCellBuilder`, `emptyStateBuilder`), Material 3 light/dark theming, luminance-based event text contrast, `intl` localization, RTL layout mirroring, and `Semantics` accessibility.
