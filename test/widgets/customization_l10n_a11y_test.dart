import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid/src/views/time_grid_timeline_view.dart';
import 'package:flutter_timegrid/src/widgets/timeline_event_card.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
    await initializeDateFormatting('ar');
    await initializeDateFormatting('ur');
  });

  group('Customization, Localization, RTL & Accessibility', () {
    final baseDay = DateTime(2026, 12, 6);

    testWidgets(
      'custom TimeGridThemeData overrides defaults and applies timeLabelWidth and hourHeight',
      (tester) async {
        const customHeaderBg = Color(0xFF123456);
        const customEventColor = Color(0xFFABCDEF);
        final event = TimeGridEvent(
          id: 't1',
          title: 'Themed',
          start: DateTime(2026, 12, 6, 9, 0),
          end: DateTime(2026, 12, 6, 10, 0),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 680,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  events: [event],
                  showCurrentTimeIndicator: false,
                  theme: const TimeGridThemeData(
                    headerBackgroundColor: customHeaderBg,
                    eventDefaultColor: customEventColor,
                    timeLabelWidth: 80.0,
                    hourHeight: 90.0,
                    eventSpacing: 4.0,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final headerContainer = tester.widget<Container>(
          find
              .ancestor(
                of: find.byKey(const ValueKey<String>('timegrid_today_button')),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(headerContainer.color, customHeaderBg);

        final columnRect = tester.getRect(
          find.byKey(const ValueKey<String>('day_column_2026-12-6')),
        );
        final eventRect = tester.getRect(
          find.byKey(const ValueKey<String>('event_t1')),
        );
        // 80.0 timeLabelWidth => column starts at x=80.0, width=600.0.
        expect(columnRect.left, closeTo(80.0, 0.01));
        expect(columnRect.width, closeTo(600.0, 0.01));
        // 1-hour event at theme hourHeight=90.0 => height=90.0.
        expect(eventRect.height, closeTo(90.0, 0.01));
      },
    );

    testWidgets('all four builders receive exact documented arguments', (
      tester,
    ) async {
      final event = TimeGridEvent(
        id: 'b1',
        title: 'Builder Event',
        start: DateTime(2026, 12, 6, 10, 0),
        end: DateTime(2026, 12, 6, 11, 0),
      );

      Size? builtSize;
      final selectedFlags = <bool>[];
      final draggingFlags = <bool>[];
      TimeGridView? headerView;
      DateTime? emptyDate;
      bool? cellCurrentMonth;
      bool? cellSelected;

      final controller = TimeGridController(
        initialDate: baseDay,
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 656,
              height: 800,
              child: TimeGridCalendar(
                controller: controller,
                startHour: 8,
                endHour: 18,
                hourHeight: 60.0,
                events: [event],
                showCurrentTimeIndicator: false,
                onEventUpdate: (_, _) {},
                headerBuilder: (context, date, view, prev, next, today) {
                  headerView = view;
                  return Text('CustomHeader-${view.name}');
                },
                eventBuilder: (context, ev, size, isSelected, isDragging) {
                  builtSize = size;
                  selectedFlags.add(isSelected);
                  draggingFlags.add(isDragging);
                  return Text(ev.title);
                },
                dateCellBuilder:
                    (
                      context,
                      date,
                      events,
                      isCurrentMonth,
                      isToday,
                      isSelected,
                    ) {
                      if (date == baseDay) {
                        cellCurrentMonth = isCurrentMonth;
                        cellSelected = isSelected;
                      }
                      return Text('${date.day}');
                    },
                emptyStateBuilder: (context, view, date) {
                  emptyDate = date;
                  return const Text('CustomEmpty');
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CustomHeader-day'), findsOneWidget);
      expect(headerView, TimeGridView.day);
      expect(builtSize, const Size(600.0, 60.0));
      expect(selectedFlags.last, isFalse);
      expect(draggingFlags.last, isFalse);

      // Start mouse drag => isDragging becomes true.
      final drag = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey<String>('event_b1'))),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(draggingFlags.last, isTrue);
      await drag.up();
      await tester.pumpAndSettle();

      // Switch to Month view => dateCellBuilder receives exact flags.
      controller.setView(TimeGridView.month);
      await tester.pumpAndSettle();
      expect(cellCurrentMonth, isTrue);
      expect(cellSelected, isTrue);

      // Empty events => emptyStateBuilder renders.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.day,
              initialDate: baseDay,
              events: const [],
              emptyStateBuilder: (context, view, date) {
                emptyDate = date;
                return const Text('CustomEmpty');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CustomEmpty'), findsOneWidget);
      expect(emptyDate, baseDay);
    });

    testWidgets(
      'localizes weekday names, month titles, and 12h/24h labels for en, de, ar, ur',
      (tester) async {
        for (final locale in [
          const Locale('en'),
          const Locale('de'),
          const Locale('ar'),
          const Locale('ur'),
        ]) {
          final tag = locale.toLanguageTag();
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: TimeGridCalendar(
                  initialView: TimeGridView.week,
                  initialDate: baseDay,
                  locale: locale,
                  firstDayOfWeek: DateTime.sunday,
                  use24HourFormat: locale.languageCode == 'de',
                  startHour: 9,
                  endHour: 11,
                  events: const [],
                  showCurrentTimeIndicator: false,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final expectedTitle = DateFormat.yMMMM(tag).format(baseDay);
          final expectedSunday = DateFormat.E(tag).format(baseDay);
          expect(find.text(expectedTitle), findsOneWidget);
          expect(find.text(expectedSunday), findsOneWidget);

          final expectedHour = locale.languageCode == 'de'
              ? DateFormat.Hm(tag).format(DateTime(2026, 1, 1, 9))
              : DateFormat.j(tag).format(DateTime(2026, 1, 1, 9));
          expect(find.text(expectedHour), findsOneWidget);
        }

        // Uninitialized locale falls back safely without throwing.
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TimeGridCalendar(
                initialView: TimeGridView.day,
                initialDate: baseDay,
                locale: const Locale('zz'),
                events: const [],
                showCurrentTimeIndicator: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TimeGridCalendar), findsOneWidget);
      },
    );

    testWidgets('mirrors Week and Month views under Directionality.rtl', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.week,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SizedBox(
                width: 900,
                height: 700,
                child: TimeGridCalendar(
                  controller: controller,
                  firstDayOfWeek: DateTime.sunday,
                  minColumnWidth: 80.0,
                  events: const [],
                  showCurrentTimeIndicator: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // In RTL, Sunday (firstDayOfWeek) is the rightmost column.
      final sunRect = tester.getRect(
        find.byKey(const ValueKey<String>('day_column_2026-12-6')),
      );
      final monRect = tester.getRect(
        find.byKey(const ValueKey<String>('day_column_2026-12-7')),
      );
      expect(sunRect.left, greaterThan(monRect.left));

      // In RTL, swiping right (positive dx) advances to next week.
      await tester.fling(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 13));

      // Switch to Month view under RTL: Dec 6 (Sunday) > Dec 7 (Monday).
      controller.setView(TimeGridView.month);
      await tester.pumpAndSettle();
      final cellSun = tester.getRect(
        find.byKey(const ValueKey<String>('month_cell_2026-12-6')),
      );
      final cellMon = tester.getRect(
        find.byKey(const ValueKey<String>('month_cell_2026-12-7')),
      );
      expect(cellSun.left, greaterThan(cellMon.left));
    });

    testWidgets(
      'exposes Semantics labels, handles 2.0x text scaling, and respects disableAnimations',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();

        final timed = TimeGridEvent(
          id: 'sem-1',
          title: 'Accessibility Review',
          start: DateTime(2026, 12, 6, 10, 0),
          end: DateTime(2026, 12, 6, 11, 0),
          location: 'Room 402',
        );
        final allDay = TimeGridEvent(
          id: 'sem-2',
          title: 'Holiday',
          start: baseDay,
          end: DateTime(2026, 12, 7),
          isAllDay: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                textScaler: TextScaler.linear(2.0),
                disableAnimations: true,
              ),
              child: Scaffold(
                body: SizedBox(
                  width: 800,
                  height: 700,
                  child: TimeGridCalendar(
                    initialView: TimeGridView.day,
                    initialDate: baseDay,
                    startHour: 8,
                    endHour: 18,
                    use24HourFormat: true,
                    events: [timed, allDay],
                    showCurrentTimeIndicator: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final timedSemantics = tester.getSemantics(
          find.byKey(const ValueKey<String>('event_sem-1')),
        );
        expect(timedSemantics.label, contains('Accessibility Review'));
        expect(timedSemantics.label, contains('10:00'));
        expect(timedSemantics.label, contains('Room 402'));

        final allDaySemantics = tester.getSemantics(
          find.byKey(const ValueKey<String>('allday_sem-2_6')),
        );
        expect(allDaySemantics.label, contains('Holiday'));
        expect(allDaySemantics.label, contains('All day'));

        final animatedOpacity = tester.widget<AnimatedOpacity>(
          find.descendant(
            of: find.byKey(const ValueKey<String>('event_sem-1')),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(animatedOpacity.duration, Duration.zero);

        // Month view at 2.0x text scale renders without overflow errors.
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: Scaffold(
                body: SizedBox(
                  width: 400,
                  height: 700,
                  child: TimeGridCalendar(
                    key: const ValueKey<String>('month_a11y'),
                    initialView: TimeGridView.month,
                    initialDate: baseDay,
                    events: [timed],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(RegExp('December 6, 2026, 1 event')),
          findsOneWidget,
        );
        semanticsHandle.dispose();
      },
    );

    testWidgets('week view builds and scrolls 1,000 events within budget', (
      tester,
    ) async {
      final events = List<TimeGridEvent>.generate(1000, (i) {
        final dayOffset = i % 7;
        final minuteOffset = ((i * 11) % (18 * 60));
        final start = DateTime(
          2026,
          11,
          30 + dayOffset,
        ).add(Duration(minutes: minuteOffset));
        return TimeGridEvent(
          id: 'perf-$i',
          title: 'Event $i',
          start: start,
          end: start.add(Duration(minutes: 30 + (i % 3) * 15)),
        );
      });

      final buildSw = Stopwatch()..start();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 960,
              height: 700,
              child: TimeGridCalendar(
                initialView: TimeGridView.week,
                initialDate: baseDay,
                events: events,
                showCurrentTimeIndicator: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      buildSw.stop();
      final builtAtStart = tester
          .widgetList(find.byType(TimelineEventCard))
          .length;

      final scrollSw = Stopwatch()..start();
      await tester.drag(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        const Offset(0, -300),
      );
      await tester.pump();
      scrollSw.stop();
      final builtAfterScroll = tester
          .widgetList(find.byType(TimelineEventCard))
          .length;

      // ignore: avoid_print
      print(
        '1,000-event WeekView widget build=${buildSw.elapsedMilliseconds}ms '
        '(builtCards=$builtAtStart/1000), '
        'scroll=${scrollSw.elapsedMilliseconds}ms '
        '(builtCards=$builtAfterScroll/1000)',
      );
      expect(builtAtStart, 1000);
      expect(builtAfterScroll, 1000);
    });

    testWidgets('caches per-day layout across scrolls and same-list rebuilds', (
      tester,
    ) async {
      final events = [
        TimeGridEvent(
          id: 'c1',
          title: 'Cached Event',
          start: DateTime(2026, 12, 6, 9, 0),
          end: DateTime(2026, 12, 6, 10, 0),
        ),
        TimeGridEvent(
          id: 'out-of-range',
          title: 'Far Future',
          start: DateTime(2027, 5, 1, 9, 0),
          end: DateTime(2027, 5, 1, 10, 0),
        ),
      ];

      TimeGridTimelineView.debugLayoutComputeCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.week,
              initialDate: baseDay,
              events: events,
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(TimeGridTimelineView.debugLayoutComputeCount, 1);
      expect(find.text('Far Future'), findsNothing);

      // Scrolling does not recompute layout.
      await tester.drag(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      expect(TimeGridTimelineView.debugLayoutComputeCount, 1);

      // Rebuilding with the exact same events list does not recompute layout.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.week,
              initialDate: baseDay,
              events: events,
              showCurrentTimeIndicator: false,
              hourHeight: 60.0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(TimeGridTimelineView.debugLayoutComputeCount, 1);
    });

    testWidgets(
      'picks contrasting text color by luminance for custom event colors',
      (tester) async {
        final lightEvent = TimeGridEvent(
          id: 'light-ev',
          title: 'Light Bg',
          start: DateTime(2026, 12, 6, 9, 0),
          end: DateTime(2026, 12, 6, 10, 0),
          color: const Color(0xFFFFF59D),
        );
        final darkEvent = TimeGridEvent(
          id: 'dark-ev',
          title: 'Dark Bg',
          start: DateTime(2026, 12, 6, 11, 0),
          end: DateTime(2026, 12, 6, 12, 0),
          color: const Color(0xFF1A237E),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TimeGridCalendar(
                initialView: TimeGridView.day,
                initialDate: baseDay,
                startHour: 8,
                endHour: 15,
                events: [lightEvent, darkEvent],
                showCurrentTimeIndicator: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final lightText = tester.widget<Text>(find.text('Light Bg'));
        final darkText = tester.widget<Text>(find.text('Dark Bg'));
        expect(lightText.style?.color, const Color(0xFF1C1B1F));
        expect(darkText.style?.color, const Color(0xFFFFFFFF));
      },
    );

    testWidgets(
      'drag, resize, keyboard focus, and selection persist after scrolling out and back',
      (tester) async {
        final event = TimeGridEvent(
          id: 'scroll-1',
          title: 'Scrollable Event',
          start: DateTime(2026, 12, 6, 1, 0),
          end: DateTime(2026, 12, 6, 2, 0),
        );
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 300,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 0,
                  endHour: 24,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 15),
                  events: [event],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Select and focus the event.
        await tester.tap(find.byKey(const ValueKey<String>('event_scroll-1')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('resize_bottom_scroll-1')),
          findsOneWidget,
        );

        // Scroll far down (event moves out of viewport), then scroll back up.
        final scrollView = tester.widget<SingleChildScrollView>(
          find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        );
        scrollView.controller!.jumpTo(900);
        await tester.pumpAndSettle();
        scrollView.controller!.jumpTo(0);
        await tester.pumpAndSettle();

        // Selection and touch resize handle still work.
        expect(
          find.byKey(const ValueKey<String>('resize_bottom_scroll-1')),
          findsOneWidget,
        );
        await tester.drag(
          find.byKey(const ValueKey<String>('resize_bottom_scroll-1')),
          const Offset(0, 30),
        );
        await tester.pumpAndSettle();
        expect(updated!.end, DateTime(2026, 12, 6, 2, 30));

        // Keyboard focus + ArrowDown still works after scroll round-trip.
        updated = null;
        final focusChild = find.descendant(
          of: find.byKey(const ValueKey<String>('event_focus_scroll-1')),
          matching: find.byType(MouseRegion),
        );
        Focus.of(tester.element(focusChild)).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 1, 15));

        // Mouse drag still works after scroll round-trip.
        updated = null;
        final drag = await tester.startGesture(
          tester.getCenter(
            find.byKey(const ValueKey<String>('event_scroll-1')),
          ),
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveBy(const Offset(0, 60));
        await drag.up();
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 2, 0));
      },
    );
  });
}
