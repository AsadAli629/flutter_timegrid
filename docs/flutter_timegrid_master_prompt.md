# flutter\_timegrid — Revised Master Prompt (Milestone-Based)

Copy everything under "The prompt" into your coding agent. Changes from v1: milestone checkpoints, API-first design, prior-art research, fixed policy decisions, and the missing requirements (accessibility, RTL, pub points, topics, goldens, performance targets).

## The prompt

---

### Role

Act as a senior Flutter package architect and open-source maintainer. Build `flutter_timegrid`, a production-quality calendar and scheduling UI package for pub.dev. Work in milestones. **Stop at the end of every milestone, report real results, and wait for my approval before continuing.**

### Ground rules (stated once, apply everywhere)

- Verify before claiming. Run the commands. Report failures honestly.
- No placeholder or fake implementations, no silent no-ops for unsupported interactions, no TODOs for core features.
- Do not publish to pub.dev, create a GitHub release, or take any irreversible public action without my explicit approval.
- Do not invent screenshots, badges, download counts, or unsupported features in docs.
- If a command cannot run (no network, missing tool), say so and ask me; do not guess the result.

### Identity

| Item | Value |
| --- | --- |
| Package name | `flutter_timegrid` |
| Repository | `https://github.com/AsadAli629/flutter_timegrid` |
| Import | `package:flutter_timegrid/flutter_timegrid.dart` |
| Main widget | `TimeGridCalendar` |
| Controller | `TimeGridController` |
| Event model | `TimeGridEvent` |
| Theme | `TimeGridThemeData` |
| Tagline | One calendar. Multiple views. Complete control. |

The design is Google Calendar-inspired in UX only. Use original branding and assets.

**Pub.dev description (draft, max 180 characters):** Flutter calendar and scheduler with day, 3-day, week and month views, drag-and-drop rescheduling, event resizing, overlapping-event layout, and theming.

**Topics (pubspec `topics:`, max 5):** `calendar`, `scheduler`, `timeline`, `week-view`, `drag-and-drop`.

### Phase 0 — Name check and prior art (do this first)

1. Check availability:

   ```bash
   curl -i https://pub.dev/api/packages/flutter_timegrid
   ```
   - 200 with metadata: name is taken. Stop and ask me.
   - 404: name appears free. Record the date and result in `docs/PROJECT_NOTES.md`.
   - Anything else, or no network: inconclusive. Stop and ask me to check manually.
   - Never rename the package on your own.
2. Research prior art using live searches, not memory. Review at least: `calendar_view`, `kalender`, `syncfusion_flutter_calendar`, `flutter_week_view`, `table_calendar`, `timetable`, plus any others that rank for "flutter calendar" or "flutter week view" on pub.dev.
3. Write `docs/PRIOR_ART.md`: a comparison table (views, drag/resize, overlap layout, theming, license, maintenance status, dependencies) and a short, honest statement of what `flutter_timegrid` does differently. Do not disparage other packages; only state verifiable facts.

**Checkpoint: report results and wait for approval.**

### Phase 1 — Public API design (no implementation yet)

Produce `docs/API_DESIGN.md` containing Dart signatures only (no bodies) for:

- `TimeGridEvent`, `TimeGridView`, `TimeGridController`
- `TimeGridCalendar` (all constructor parameters and callbacks)
- `TimeGridThemeData`
- Builder typedefs (event, header, date cell, empty state)
- The callback contract: how the host app receives created, moved, and resized events and supplies the updated list back

Include one short usage snippet per view. Call out any decision you are unsure about. Keep the public surface small; export only through `lib/flutter_timegrid.dart`.

**Checkpoint: wait for my approval of the API. Treat the approved sketch as the contract.**

### Fixed decisions (do not reinterpret)

**Date and time policy**

- Events use local `DateTime` values and are treated as wall-clock times. Never convert time zones silently.
- Timed events require `end > start`. Reject invalid input with an `ArgumentError` (or `assert` in debug only if documented).
- Events crossing midnight or spanning several days are split into per-day segments for layout, while the original event remains one object.
- All-day events use date-only semantics. `end` is exclusive and normalized to midnight.
- Display positions are computed from wall-clock hours. On DST transition days, the timeline is drawn as 24 uniform hour rows, and events are positioned by wall-clock time. Document this, including the skipped and repeated hour.
- Named time zones are not supported. State this in the README.

**Dependencies**

- Allowed: Flutter SDK and `intl` (for locale-aware formatting). Nothing else at runtime.
- No state-management packages and no backend or Firebase.
- Dev dependencies only as needed (`flutter_test`, `flutter_lints`).

**Gesture policy**

- Touch: long-press an event to start drag; scrolling must never be hijacked. Resize handles appear only after the event is selected or long-pressed, with a minimum 44 dp touch target.
- Mouse and trackpad: click-drag an event body to move; drag the top or bottom edge to resize; cursor changes on hover.
- Keyboard (desktop): arrow keys move the focused event by one snap interval; Shift+arrow resizes; Enter activates the tap callback; Escape cancels a drag.
- The package never mutates the host's event list. It only calls callbacks with proposed new values.

**Targets**

- Platforms: Android, iOS, Web, Windows, macOS, Linux.
- SDK constraints: choose the lowest versions you actually test. State the tested Flutter and Dart versions in the README.
- The package must be WASM-compatible (no `dart:html`, `dart:io` in library code).

### Milestone 1 — Foundation and engines (v0.1 scope, part 1)

- Scaffold per the folder structure below, `pubspec.yaml`, `analysis_options.yaml`, MIT `LICENSE` (copyright holder left as a clearly marked placeholder for me to fill), `.github/workflows/flutter.yml`.
- Models: `TimeGridEvent` (immutable, validated, `==`/`hashCode`, `copyWith`, metadata), `TimeGridView`.
- `DateEngine`: day, week (configurable first weekday), and month boundaries; leap years; DST-safe date arithmetic (use calendar-day arithmetic, not `Duration(days:)`).
- `EventFilterEngine`: events per day, per range, per month cell; handles multi-day and all-day.
- `EventLayoutEngine`: pure Dart, no widget imports. Groups connected overlapping events, assigns columns, computes width fractions. Must handle nested, identical, adjacent, cross-midnight, and 1,000-event inputs. Include a performance test (1,000 events laid out in well under 100 ms on CI; record the actual number).
- `TimeGridController` (`ChangeNotifier`): selected date, view, next, previous, today, `dispose`.
- Tests for everything above, including the A/B/C example (09:00–11:00, 09:30–10:30, 10:00–12:00).

Run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`. **Checkpoint.**

### Milestone 2 — Day and week views (v0.1 scope, part 2)

- Day view and week view with shared timeline, configurable start/end hour and slot interval, hour and half-hour lines, current-time indicator, all-day section, overlap layout, scrolling, header with previous/next/today.
- Week view horizontal scrolling when columns would fall below a minimum width.
- Swipe navigation that does not conflict with vertical scrolling.
- Basic theming via `TimeGridThemeData` with Material 3 defaults and dark mode.
- Widget tests: events render at correct vertical offsets, header controls work, empty calendar renders, dark theme renders.

**Checkpoint.** Include screenshots produced by real golden tests or a real run, not mockups.

### Milestone 3 — Three-day and month views, tap and create (v0.2)

- Three-day view (shared axis, three columns, navigation by three days).
- Month view: correct week rows, events in cells, `+N more` overflow, date tap, event tap, configurable first weekday, readable on a 360 dp-wide screen.
- Event tap callback; long-press on an empty slot triggers `onEventCreate(start, end)` with snapped values.
- All-day event rendering in day, three-day, and week views.
- Widget tests for each view and callback.

**Checkpoint.**

### Milestone 4 — Drag, resize, snapping (v0.3)

- Drag within a day and across days; resize from top and bottom; snap to the configured interval; enforce minimum duration; clamp to the visible timeline.
- Live preview ghost while dragging; callbacks fire only on release (`onEventUpdate(oldEvent, newEvent)`), cancel restores the original.
- Edge auto-scroll while dragging near the viewport edge.
- Implements the gesture policy above (touch, mouse, keyboard).
- Gesture tests with exact expected `start`/`end` values after drag and resize, snapping tests, disabled-interaction tests.

**Checkpoint.**

### Milestone 5 — Customization, localization, accessibility (v0.4)

- Full builder support: event, header, date cell, empty state. Event card defaults overridable via theme.
- Locale-aware weekday, month, and time formatting through `intl`; 12h and 24h; configurable first weekday; RTL layout support.
- Document clearly what is built in and what the host supplies (for example, `initializeDateFormatting` for non-default locales).
- Accessibility: `Semantics` labels on events and cells (title, time range, location), focus order, visible focus indicators, respect for text scaling and reduced motion, sufficient contrast in default themes.
- Performance acceptance: the example app with 1,000 events must scroll without sustained dropped frames in profile mode on a mid-range device or the best available substitute. Report what you actually measured and on what.

**Checkpoint.**

### Milestone 6 — Example app, docs, release readiness

- Example app (split into multiple files, not one huge `main.dart`): view switcher, create/edit dialog, drag and resize, overlapping events, all-day events, dark mode toggle, custom colors, 12h/24h toggle, locale toggle, realistic sample data.
- Real screenshots captured from the example app (or golden images) stored in `doc/images/` and referenced from the README.
- README with: title, tagline, overview, features, platforms, installation, a usage section per view, event model, controller, creation, drag and resize, builders, theming, dark mode, localization, configuration reference, screenshots, example instructions, testing, limitations and date/time behavior, contributing, license, repo link. Put "flutter calendar", "week view", "scheduler", and "drag and drop" naturally in the first paragraph. Include a short, factual "How it compares" section based on `PRIOR_ART.md`.
- Every README snippet must compile against the real API. Verify by compiling the snippets or including them in the example.
- `CHANGELOG.md` with an unreleased section only, `CONTRIBUTING.md` (setup, tests, formatting, PR expectations).
- Doc comments on all public members; aim for full dartdoc coverage and run `dart doc` to confirm no warnings.
- Use `^1.0.0` in the README only if labeled as an example until the real version exists.

**Checkpoint.**

### Final audit

Run and report real output:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
cd example && flutter build web   # plus any other platform available locally
flutter pub publish --dry-run
```

Also verify:

- Every documented API exists and every README example matches it.
- Imports consistently use `package:flutter_timegrid/flutter_timegrid.dart`.
- Search the repo for `chronoview`, `chrono_view`, `time_grid_calendar`, and any old or temporary names. None should remain.
- Only the public API is exported.
- Pub points self-check: valid pubspec, example present, platform tags, documentation, no analysis issues.

### Final report format

1. Name check result and date
2. Package and repository details
3. Project structure
4. Implemented features
5. Features not implemented
6. Dependencies
7. Test, analysis, and formatting results (actual output)
8. `flutter pub publish --dry-run` result
9. Example app build result per platform
10. Performance measurements
11. Known limitations
12. Exact commands to run the example

If anything failed, say so and explain. Do not publish.

### Target folder structure

```text
flutter_timegrid/
├── lib/
│   ├── flutter_timegrid.dart
│   └── src/
│       ├── controller/
│       ├── models/
│       ├── engine/        # date, filter, layout (pure Dart)
│       ├── gestures/
│       ├── theme/
│       ├── widgets/
│       └── views/
├── example/
├── test/                  # models, engine, controller, widgets, gestures
├── doc/images/
├── docs/                  # PROJECT_NOTES, PRIOR_ART, API_DESIGN
├── .github/workflows/flutter.yml
├── README.md  CHANGELOG.md  LICENSE  CONTRIBUTING.md
├── analysis_options.yaml
└── pubspec.yaml
```

You may improve this structure if you explain why.

---

## Notes for you (not part of the prompt)

- Fill in the LICENSE copyright holder yourself before release.
- If your agent has no network access, do Phase 0 manually and paste the results in.
- Review `API_DESIGN.md` carefully. It is the cheapest place to fix mistakes.
- Keyword strategy: the package name is a brand, so discoverability comes from the pub.dev description, `topics:`, the README opening, and the GitHub repo description and topics. Keep those four in sync.
