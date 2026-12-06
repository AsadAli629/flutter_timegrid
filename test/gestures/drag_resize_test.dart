import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Drag, Resize, Snapping & Keyboard', () {
    final baseDay = DateTime(2026, 12, 6);

    TimeGridEvent makeEvent({
      String id = 'e1',
      int startHour = 10,
      int startMinute = 0,
      int endHour = 11,
      int endMinute = 0,
    }) {
      return TimeGridEvent(
        id: id,
        title: 'Meeting',
        start: DateTime(2026, 12, 6, startHour, startMinute),
        end: DateTime(2026, 12, 6, endHour, endMinute),
      );
    }

    testWidgets(
      'mouse drag moves event by exact snapped pixels and passes exact oldEvent',
      (tester) async {
        final original = makeEvent();
        TimeGridEvent? capturedOld;
        TimeGridEvent? capturedNew;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 15),
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (oldEvent, newEvent) {
                    capturedOld = oldEvent;
                    capturedNew = newEvent;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final gesture = await tester.startGesture(
          center,
          kind: PointerDeviceKind.mouse,
        );
        // +45 px at 60 px/h = +45 minutes => 10:45 - 11:45.
        await gesture.moveBy(const Offset(0, 45));
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsOneWidget,
        );
        await gesture.up();
        await tester.pumpAndSettle();

        expect(capturedOld, same(original));
        expect(capturedNew!.start, DateTime(2026, 12, 6, 10, 45));
        expect(capturedNew!.end, DateTime(2026, 12, 6, 11, 45));
      },
    );

    testWidgets('touch long-press drag moves event, normal touch drag scrolls', (
      tester,
    ) async {
      final original = makeEvent();
      TimeGridEvent? updated;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 400,
              child: TimeGridCalendar(
                initialView: TimeGridView.day,
                initialDate: baseDay,
                startHour: 0,
                endHour: 24,
                hourHeight: 60.0,
                snapInterval: const Duration(minutes: 15),
                events: [original],
                showCurrentTimeIndicator: false,
                onEventUpdate: (_, newEvent) => updated = newEvent,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll vertically first so the 10:00 event is visible in 400 px height.
      final scrollFinder = find.byKey(
        const ValueKey<String>('timegrid_vertical_scroll'),
      );
      final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
      scrollView.controller!.jumpTo(480);
      await tester.pumpAndSettle();

      // Normal touch drag without long-press must scroll, NOT move event.
      await tester.drag(
        find.byKey(const ValueKey<String>('event_e1')),
        const Offset(0, -60),
      );
      await tester.pumpAndSettle();
      expect(updated, isNull);
      expect(scrollView.controller!.offset, greaterThan(480));

      // Long-press touch drag moves the event by +30 px (+30 min).
      final center = tester.getCenter(
        find.byKey(const ValueKey<String>('event_e1')),
      );
      final touch = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 600));
      await touch.moveBy(const Offset(0, 30));
      await tester.pump();
      await touch.up();
      await tester.pumpAndSettle();

      expect(updated, isNotNull);
      expect(updated!.start, DateTime(2026, 12, 6, 10, 30));
      expect(updated!.end, DateTime(2026, 12, 6, 11, 30));
    });

    testWidgets('drags event across days in threeDay view', (tester) async {
      final original = makeEvent();
      TimeGridEvent? updated;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 656,
              height: 800,
              child: TimeGridCalendar(
                initialView: TimeGridView.threeDay,
                initialDate: baseDay,
                startHour: 8,
                endHour: 18,
                hourHeight: 60.0,
                minColumnWidth: 100.0,
                events: [original],
                showCurrentTimeIndicator: false,
                onEventUpdate: (_, newEvent) => updated = newEvent,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 656 - 56 gutter = 600 => 200 px per day column.
      final center = tester.getCenter(
        find.byKey(const ValueKey<String>('event_e1')),
      );
      final gesture = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(200, 60));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(updated!.start, DateTime(2026, 12, 7, 11, 0));
      expect(updated!.end, DateTime(2026, 12, 7, 12, 0));
    });

    testWidgets(
      'resizes top and bottom edges with mouse and 44dp touch handles',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 12);
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 15),
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final eventRect = tester.getRect(
          find.byKey(const ValueKey<String>('event_e1')),
        );

        // Mouse drag top edge down by +30 px => 10:30 - 12:00.
        final mouseTop = await tester.startGesture(
          Offset(eventRect.center.dx, eventRect.top + 3),
          kind: PointerDeviceKind.mouse,
        );
        await mouseTop.moveBy(const Offset(0, 30));
        await tester.pump();
        await mouseTop.up();
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 10, 30));
        expect(updated!.end, DateTime(2026, 12, 6, 12, 0));

        // Tap event to reveal 44 dp touch resize handles.
        updated = null;
        await tester.tap(find.byKey(const ValueKey<String>('event_e1')));
        await tester.pumpAndSettle();

        final bottomHandle = find.byKey(
          const ValueKey<String>('resize_bottom_e1'),
        );
        expect(bottomHandle, findsOneWidget);
        expect(tester.getSize(bottomHandle).height, greaterThanOrEqualTo(44.0));

        // Drag bottom touch handle down by +30 px => 10:00 - 12:30.
        await tester.drag(bottomHandle, const Offset(0, 30));
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 10, 0));
        expect(updated!.end, DateTime(2026, 12, 6, 12, 30));
      },
    );

    testWidgets(
      'snaps to 30m, enforces minEventDuration, clamps edges, and skips no-op',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 11);
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 9,
                  endHour: 12,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 30),
                  minEventDuration: const Duration(minutes: 30),
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rect = tester.getRect(
          find.byKey(const ValueKey<String>('event_e1')),
        );

        // No-op: drag by +5 px -> snaps back to 10:00 -> no callback.
        final noOp = await tester.startGesture(
          rect.center,
          kind: PointerDeviceKind.mouse,
        );
        await noOp.moveBy(const Offset(0, 5));
        await noOp.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);

        // Snap 30 min + clamp to startHour (9:00): drag up by -200 px.
        final clampTop = await tester.startGesture(
          rect.center,
          kind: PointerDeviceKind.mouse,
        );
        await clampTop.moveBy(const Offset(0, -200));
        await clampTop.up();
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 9, 0));
        expect(updated!.end, DateTime(2026, 12, 6, 10, 0));

        // Min duration 30 min: drag bottom edge up by -55 px -> 10:00 - 10:30.
        updated = null;
        final minDur = await tester.startGesture(
          Offset(rect.center.dx, rect.bottom - 3),
          kind: PointerDeviceKind.mouse,
        );
        await minDur.moveBy(const Offset(0, -55));
        await minDur.up();
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 10, 0));
        expect(updated!.end, DateTime(2026, 12, 6, 10, 30));
      },
    );

    testWidgets(
      'Escape cancels active drag with no callback; keyboard moves and resizes',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 11);
        TimeGridEvent? updated;
        TimeGridEvent? tapped;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 15),
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventTap: (e) => tapped = e,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Focus the event card.
        final focusFinder = find.byKey(
          const ValueKey<String>('event_focus_e1'),
        );
        final focusChild = find.descendant(
          of: focusFinder,
          matching: find.byType(MouseRegion),
        );
        Focus.of(tester.element(focusChild)).requestFocus();
        await tester.pump();

        // Start mouse drag, then press Escape -> cancels with no callback.
        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final gesture = await tester.startGesture(
          center,
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveBy(const Offset(0, 60));
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsNothing,
        );
        await gesture.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);

        // Keyboard ArrowDown moves by +15 min.
        Focus.of(tester.element(focusChild)).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 10, 15));
        expect(updated!.end, DateTime(2026, 12, 6, 11, 15));

        // Keyboard Shift+ArrowDown resizes bottom by +15 min.
        updated = null;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(updated!.start, DateTime(2026, 12, 6, 10, 0));
        expect(updated!.end, DateTime(2026, 12, 6, 11, 15));

        // Enter fires onEventTap.
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(tapped, original);
      },
    );

    testWidgets(
      'enableDrag=false and enableResize=false disable interactions',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 11);
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  enableDrag: false,
                  enableResize: false,
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rect = tester.getRect(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final drag = await tester.startGesture(
          rect.center,
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveBy(const Offset(0, 60));
        await drag.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);

        await tester.tap(find.byKey(const ValueKey<String>('event_e1')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('resize_bottom_e1')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'edge auto-scroll moves vertical scroll offset near bottom edge',
      (tester) async {
        final original = makeEvent(startHour: 2, endHour: 3);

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
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, _) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollFinder = find.byKey(
          const ValueKey<String>('timegrid_vertical_scroll'),
        );
        final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
        expect(scrollView.controller!.offset, 0.0);

        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final gesture = await tester.startGesture(
          center,
          kind: PointerDeviceKind.mouse,
        );
        // Move near bottom edge of 300 px viewport (e.g. y = 285).
        await gesture.moveTo(Offset(center.dx, 285));
        await tester.pump(const Duration(milliseconds: 120));
        expect(scrollView.controller!.offset, greaterThan(0.0));

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'all-day and cross-midnight events are tap-only and do not drag/resize',
      (tester) async {
        final allDay = TimeGridEvent(
          id: 'allday-1',
          title: 'All Day',
          start: baseDay,
          end: DateTime(2026, 12, 7),
          isAllDay: true,
        );
        final crossMidnight = TimeGridEvent(
          id: 'night-1',
          title: 'Night Shift',
          start: DateTime(2026, 12, 6, 22, 0),
          end: DateTime(2026, 12, 7, 2, 0),
        );
        TimeGridEvent? updated;
        final tappedIds = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 18,
                  endHour: 24,
                  hourHeight: 60.0,
                  events: [allDay, crossMidnight],
                  showCurrentTimeIndicator: false,
                  onEventTap: (e) => tappedIds.add(e.id),
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both fire onEventTap.
        await tester.tap(
          find.byKey(const ValueKey<String>('allday_allday-1_6')),
        );
        await tester.tap(find.byKey(const ValueKey<String>('event_night-1')));
        await tester.pumpAndSettle();
        expect(tappedIds, ['allday-1', 'night-1']);

        // Cross-midnight event shows no resize handles when selected.
        expect(
          find.byKey(const ValueKey<String>('resize_bottom_night-1')),
          findsNothing,
        );

        // Mouse drag on cross-midnight event does not call onEventUpdate.
        final nightCenter = tester.getCenter(
          find.byKey(const ValueKey<String>('event_night-1')),
        );
        final drag = await tester.startGesture(
          nightCenter,
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveBy(const Offset(0, -60));
        await drag.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);
      },
    );

    testWidgets('drag and resize do nothing when onEventUpdate is null', (
      tester,
    ) async {
      final original = makeEvent(startHour: 10, endHour: 11);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: TimeGridCalendar(
                initialView: TimeGridView.day,
                initialDate: baseDay,
                startHour: 8,
                endHour: 18,
                hourHeight: 60.0,
                events: [original],
                showCurrentTimeIndicator: false,
                onEventUpdate: null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final center = tester.getCenter(
        find.byKey(const ValueKey<String>('event_e1')),
      );
      final drag = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
        findsNothing,
      );
      await drag.up();

      await tester.tap(find.byKey(const ValueKey<String>('event_e1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('resize_bottom_e1')),
        findsNothing,
      );
    });

    testWidgets(
      'Escape cancels during touch long-press drag with no callback',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 11);
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final focusChild = find.descendant(
          of: find.byKey(const ValueKey<String>('event_focus_e1')),
          matching: find.byType(MouseRegion),
        );
        Focus.of(tester.element(focusChild)).requestFocus();
        await tester.pump();

        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final touch = await tester.startGesture(center);
        await tester.pump(const Duration(milliseconds: 600));
        await touch.moveBy(const Offset(0, 60));
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsOneWidget,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsNothing,
        );

        await touch.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);
      },
    );

    testWidgets(
      'mouse hover shows resize cursor on edge and grab cursor on body',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 12);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, _) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rect = tester.getRect(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        // Hover over body -> grab cursor.
        await mouse.moveTo(rect.center);
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.grab,
        );

        // Hover over top edge -> resizeUpDown cursor.
        await mouse.moveTo(Offset(rect.center.dx, rect.top + 3));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.resizeUpDown,
        );
      },
    );

    testWidgets(
      'edge auto-scroll moves vertical scroll offset near bottom edge',
      (tester) async {
        final original = makeEvent(startHour: 2, endHour: 3);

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
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, _) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollFinder = find.byKey(
          const ValueKey<String>('timegrid_vertical_scroll'),
        );
        final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
        expect(scrollView.controller!.offset, 0.0);

        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final gesture = await tester.startGesture(
          center,
          kind: PointerDeviceKind.mouse,
        );
        // Move near bottom edge of 300 px viewport (e.g. y = 285).
        await gesture.moveTo(Offset(center.dx, 285));
        await tester.pump(const Duration(milliseconds: 120));
        expect(scrollView.controller!.offset, greaterThan(0.0));

        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'all-day and cross-midnight events are tap-only and do not drag/resize',
      (tester) async {
        final allDay = TimeGridEvent(
          id: 'allday-1',
          title: 'All Day',
          start: baseDay,
          end: DateTime(2026, 12, 7),
          isAllDay: true,
        );
        final crossMidnight = TimeGridEvent(
          id: 'night-1',
          title: 'Night Shift',
          start: DateTime(2026, 12, 6, 22, 0),
          end: DateTime(2026, 12, 7, 2, 0),
        );
        TimeGridEvent? updated;
        final tappedIds = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 18,
                  endHour: 24,
                  hourHeight: 60.0,
                  events: [allDay, crossMidnight],
                  showCurrentTimeIndicator: false,
                  onEventTap: (e) => tappedIds.add(e.id),
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both fire onEventTap.
        await tester.tap(
          find.byKey(const ValueKey<String>('allday_allday-1_6')),
        );
        await tester.tap(find.byKey(const ValueKey<String>('event_night-1')));
        await tester.pumpAndSettle();
        expect(tappedIds, ['allday-1', 'night-1']);

        // Cross-midnight event shows no resize handles when selected.
        expect(
          find.byKey(const ValueKey<String>('resize_bottom_night-1')),
          findsNothing,
        );

        // Mouse drag on cross-midnight event does not call onEventUpdate.
        final nightCenter = tester.getCenter(
          find.byKey(const ValueKey<String>('event_night-1')),
        );
        final drag = await tester.startGesture(
          nightCenter,
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveBy(const Offset(0, -60));
        await drag.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);
      },
    );

    testWidgets('drag and resize do nothing when onEventUpdate is null', (
      tester,
    ) async {
      final original = makeEvent(startHour: 10, endHour: 11);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: TimeGridCalendar(
                initialView: TimeGridView.day,
                initialDate: baseDay,
                startHour: 8,
                endHour: 18,
                hourHeight: 60.0,
                events: [original],
                showCurrentTimeIndicator: false,
                onEventUpdate: null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final center = tester.getCenter(
        find.byKey(const ValueKey<String>('event_e1')),
      );
      final drag = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
        findsNothing,
      );
      await drag.up();

      await tester.tap(find.byKey(const ValueKey<String>('event_e1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('resize_bottom_e1')),
        findsNothing,
      );
    });

    testWidgets(
      'Escape cancels during touch long-press drag with no callback',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 11);
        TimeGridEvent? updated;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, newEvent) => updated = newEvent,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final focusChild = find.descendant(
          of: find.byKey(const ValueKey<String>('event_focus_e1')),
          matching: find.byType(MouseRegion),
        );
        Focus.of(tester.element(focusChild)).requestFocus();
        await tester.pump();

        final center = tester.getCenter(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final touch = await tester.startGesture(center);
        await tester.pump(const Duration(milliseconds: 600));
        await touch.moveBy(const Offset(0, 60));
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsOneWidget,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('timegrid_drag_ghost')),
          findsNothing,
        );

        await touch.up();
        await tester.pumpAndSettle();
        expect(updated, isNull);
      },
    );

    testWidgets(
      'mouse hover shows resize cursor on edge and grab cursor on body',
      (tester) async {
        final original = makeEvent(startHour: 10, endHour: 12);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: baseDay,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  events: [original],
                  showCurrentTimeIndicator: false,
                  onEventUpdate: (_, _) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rect = tester.getRect(
          find.byKey(const ValueKey<String>('event_e1')),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        // Hover over body -> grab cursor.
        await mouse.moveTo(rect.center);
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.grab,
        );

        // Hover over top edge -> resizeUpDown cursor.
        await mouse.moveTo(Offset(rect.center.dx, rect.top + 3));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.resizeUpDown,
        );
      },
    );
  });
}
