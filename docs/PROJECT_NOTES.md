# Project Notes — `flutter_timegrid`

## Package Availability Check (Phase 0)

- **Date checked:** 2026-12-06 (HTTP `Date: Sun, 06 Dec 2026 08:17:58 GMT`)
- **Command run:**
  ```bash
  curl -i https://pub.dev/api/packages/flutter_timegrid
  ```
- **Exact HTTP status:** `HTTP/1.1 404 Not Found` (`NoSuchKey: The specified key does not exist.`)
- **Conclusion:** The package name `flutter_timegrid` appears free on pub.dev as of 2026-12-06.

## Identity & Spec Summary

- **Package name:** `flutter_timegrid`
- **Repository:** `https://github.com/AsadAli629/flutter_timegrid`
- **Import:** `package:flutter_timegrid/flutter_timegrid.dart`
- **Main widget:** `TimeGridCalendar`
- **Controller:** `TimeGridController`
- **Event model:** `TimeGridEvent`
- **Theme:** `TimeGridThemeData`
- **License:** MIT
- **Runtime dependencies:** `flutter`, `intl`, `material_ui` (required by Flutter `>=3.47.0` where `package:flutter/material.dart` is deprecated)
- **SDK floor:** `sdk: ^3.13.0`, `flutter: ">=3.47.0"` (minimum required by `material_ui 1.12.0`; tested locally on Flutter `3.50.0` / Dart `3.14.0`, and on `3.47.0` + `stable` in CI)
- **Platforms:** Android, iOS, Web (WASM-compatible), Windows, macOS, Linux

## DST & Golden Test Environments

- **DST tests (`@Tags(['dst'])` in `test/engine/date_engine_dst_test.dart`):**
  - Local Windows (PKT, UTC+5, no DST) and default GitHub Actions `ubuntu-latest` (UTC, no DST) verify that calendar-day arithmetic lands on `00:00:00`, but do not experience OS DST offset jumps.
  - GitHub Actions CI runs `flutter test --tags dst` with `TZ=America/New_York` on `ubuntu-latest`, exercising true 23-hour spring-forward and 25-hour fall-back transitions.
- **Golden tests (`@Tags(['golden'])`):**
  - Golden images generated on Windows differ from Linux CI due to system font rasterization. Golden tests are tagged `@Tags(['golden'])` and excluded from Linux CI (`flutter test --exclude-tags golden`).
- **Week view swipe vs. horizontal scrolling:**
  - When week view columns fall below `minColumnWidth` and horizontal scrolling is active, horizontal swipe navigation is disabled so horizontal scrolling is not hijacked; use the header Previous/Next/Today buttons (or `TimeGridController`) to navigate.
- **Milestone 5 additions (`TimeGridThemeData` & localization):**
  - Additive `TimeGridThemeData` fields: `primaryColor`, `headerBackgroundColor`, `eventSpacing` (`1.0`), `timeLabelWidth` (`56.0`), and `hourHeight` (`double?`, overrides `TimeGridCalendar.hourHeight` when non-null).
  - Non-default locales require the host app to call `initializeDateFormatting` from `package:intl/date_symbol_data_local.dart`; uninitialized locales fall back safely via `LocaleFormatHelper.resolveLocale`.
  - Default Material 3 event cards use `colorScheme.primaryContainer` / `colorScheme.onPrimaryContainer`, which satisfies WCAG AA (>= 4.5:1) contrast in both light and dark themes.
