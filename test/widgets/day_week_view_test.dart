import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';

void main() {
  group('TimeGridCalendar Day & Week views', () {
    testWidgets(
      'renders events at exact vertical offsets, heights, and overlap widths',
      (tester) async {
        final day = DateTime(2026, 12, 6);
        final events = [
          TimeGridEvent(
            id: 'A',
            title: 'Event A',
            start: DateTime(2026, 12, 6, 9, 0),
            end: DateTime(2026, 12, 6, 11, 0),
          ),
          TimeGridEvent(
            id: 'B',
            title: 'Event B',
            start: DateTime(2026, 12, 6, 9, 30),
            end: DateTime(2026, 12, 6, 10, 30),
          ),
          TimeGridEvent(
            id: 'C',
            title: 'Event C',
            start: DateTime(2026, 12, 6, 10, 0),
            end: DateTime(2026, 12, 6, 12, 0),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 656,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: day,
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  events: events,
                  showCurrentTimeIndicator: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollTopLeft = tester.getTopLeft(
          find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        );
        final scrollWidth = tester
            .getSize(
              find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
            )
            .width;
        // Time gutter is 56.0 px wide, so day column width is 600.0 px.
        final columnWidth = scrollWidth - 56.0;
        expect(columnWidth, closeTo(600.0, 0.01));

        final rectA = tester.getRect(
          find.byKey(const ValueKey<String>('event_A')),
        );
        final rectB = tester.getRect(
          find.byKey(const ValueKey<String>('event_B')),
        );
        final rectC = tester.getRect(
          find.byKey(const ValueKey<String>('event_C')),
        );

        // startHour = 8, hourHeight = 60.0:
        // A: 09:00-11:00 -> top = 60, height = 120
        expect(rectA.top - scrollTopLeft.dy, closeTo(60.0, 0.01));
        expect(rectA.height, closeTo(120.0, 0.01));
        expect(rectA.width, closeTo(columnWidth / 3, 0.01));

        // B: 09:30-10:30 -> top = 90, height = 60
        expect(rectB.top - scrollTopLeft.dy, closeTo(90.0, 0.01));
        expect(rectB.height, closeTo(60.0, 0.01));
        expect(rectB.width, closeTo(columnWidth / 3, 0.01));

        // C: 10:00-12:00 -> top = 120, height = 120
        expect(rectC.top - scrollTopLeft.dy, closeTo(120.0, 0.01));
        expect(rectC.height, closeTo(120.0, 0.01));
        expect(rectC.width, closeTo(columnWidth / 3, 0.01));
      },
    );

    testWidgets('header next, previous, and today controls update controller', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              controller: controller,
              events: const [],
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('timegrid_next_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 7));

      await tester.tap(
        find.byKey(const ValueKey<String>('timegrid_prev_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 6));

      await tester.tap(
        find.byKey(const ValueKey<String>('timegrid_today_button')),
      );
      await tester.pumpAndSettle();
      final now = DateTime.now();
      expect(controller.selectedDate, DateTime(now.year, now.month, now.day));
    });

    testWidgets('renders empty calendar and emptyStateBuilder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.week,
              initialDate: DateTime(2026, 12, 6),
              events: const [],
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TimeGridCalendar), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.week,
              initialDate: DateTime(2026, 12, 6),
              events: const [],
              showCurrentTimeIndicator: false,
              emptyStateBuilder: (context, view, date) {
                return const Center(child: Text('No scheduled events'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No scheduled events'), findsOneWidget);
    });

    testWidgets('renders dark theme with Material 3 defaults', (tester) async {
      final darkTheme = ThemeData.dark(useMaterial3: true);
      final expectedTheme = TimeGridThemeData.fromTheme(darkTheme);

      await tester.pumpWidget(
        MaterialApp(
          theme: darkTheme,
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.week,
              initialDate: DateTime(2026, 12, 6),
              startHour: 12,
              endHour: 22,
              showCurrentTimeIndicator: false,
              events: [
                TimeGridEvent(
                  id: 'dark-1',
                  title: 'Evening Sync',
                  start: DateTime(2026, 12, 6, 18, 0),
                  end: DateTime(2026, 12, 6, 19, 0),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Evening Sync'), findsOneWidget);
      expect(expectedTheme.backgroundColor, darkTheme.colorScheme.surface);
    });

    testWidgets(
      'week view scrolls horizontally when columns fall below minColumnWidth',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 600,
                child: TimeGridCalendar(
                  initialView: TimeGridView.week,
                  initialDate: DateTime(2026, 12, 6),
                  minColumnWidth: 120.0,
                  events: const [],
                  showCurrentTimeIndicator: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final horizontalFinder = find.byKey(
          const ValueKey<String>('timegrid_horizontal_scroll'),
        );
        final scrollable = tester.widget<SingleChildScrollView>(
          horizontalFinder,
        );
        expect(scrollable.physics, isA<ClampingScrollPhysics>());

        await tester.dragFrom(const Offset(200, 300), const Offset(-200, 0));
        await tester.pumpAndSettle();
        expect(scrollable.controller!.offset, greaterThan(0));
      },
    );

    testWidgets('supports horizontal swipe navigation in Day view', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              controller: controller,
              events: const [],
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.fling(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 7));

      await tester.fling(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 6));
    });

    testWidgets('onVisibleRangeChanged fires post-frame and not during build', (
      tester,
    ) async {
      final ranges = <(DateTime, DateTime)>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.day,
              initialDate: DateTime(2026, 12, 6),
              events: const [],
              showCurrentTimeIndicator: false,
              onVisibleRangeChanged: (start, end) {
                ranges.add((start, end));
              },
            ),
          ),
        ),
      );

      // Post-frame callback fires during pumpWidget's initial frame.
      expect(ranges, hasLength(1));
      expect(ranges.first.$1, DateTime(2026, 12, 6));
      expect(ranges.first.$2, DateTime(2026, 12, 7));
    });

    testWidgets(
      'ignores initialDate and initialView when controller is supplied',
      (tester) async {
        final controller = TimeGridController(
          initialDate: DateTime(2026, 12, 10),
          initialView: TimeGridView.day,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TimeGridCalendar(
                controller: controller,
                initialDate: DateTime(2026, 1, 1),
                initialView: TimeGridView.week,
                events: const [],
                showCurrentTimeIndicator: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.selectedDate, DateTime(2026, 12, 10));
        expect(controller.view, TimeGridView.day);
      },
    );

    testWidgets('clips events outside startHour..endHour', (tester) async {
      final events = [
        TimeGridEvent(
          id: 'clipped',
          title: 'Clipped',
          start: DateTime(2026, 12, 6, 7, 0),
          end: DateTime(2026, 12, 6, 10, 0),
        ),
        TimeGridEvent(
          id: 'hidden',
          title: 'Hidden',
          start: DateTime(2026, 12, 6, 20, 0),
          end: DateTime(2026, 12, 6, 21, 0),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.day,
              initialDate: DateTime(2026, 12, 6),
              startHour: 9,
              endHour: 17,
              hourHeight: 60.0,
              events: events,
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollTopLeft = tester.getTopLeft(
        find.byKey(const ValueKey<String>('timegrid_vertical_scroll')),
      );
      final clippedRect = tester.getRect(
        find.byKey(const ValueKey<String>('event_clipped')),
      );
      // 07:00-10:00 clipped to 09:00-10:00 => top = 0, height = 60.
      expect(clippedRect.top - scrollTopLeft.dy, closeTo(0.0, 0.01));
      expect(clippedRect.height, closeTo(60.0, 0.01));
      expect(find.byKey(const ValueKey<String>('event_hidden')), findsNothing);
    });

    testWidgets('selected state toggles on event tap and clears on tap away', (
      tester,
    ) async {
      final selectedStates = <bool>[];
      final events = [
        TimeGridEvent(
          id: 'sel-1',
          title: 'Selectable',
          start: DateTime(2026, 12, 6, 10, 0),
          end: DateTime(2026, 12, 6, 11, 0),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.day,
              initialDate: DateTime(2026, 12, 6),
              startHour: 8,
              endHour: 18,
              events: events,
              showCurrentTimeIndicator: false,
              eventBuilder: (context, event, size, isSelected, isDragging) {
                selectedStates.add(isSelected);
                return Container(
                  color: isSelected ? Colors.amber : Colors.blue,
                  child: Text(event.title),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(selectedStates.last, isFalse);

      await tester.tap(find.byKey(const ValueKey<String>('event_sel-1')));
      await tester.pumpAndSettle();
      expect(selectedStates.last, isTrue);

      // Tap empty area below the event (e.g. 14:00).
      await tester.tapAt(const Offset(300, 450));
      await tester.pumpAndSettle();
      expect(selectedStates.last, isFalse);
    });
  });
}
