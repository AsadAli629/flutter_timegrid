import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Three-day, Month, Tap & Create', () {
    testWidgets('three-day view renders 3 columns and steps by 3 days', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.threeDay,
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

      expect(
        find.byKey(const ValueKey<String>('day_column_2026-12-6')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('day_column_2026-12-7')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('day_column_2026-12-8')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('timegrid_next_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 12, 9));
      expect(
        find.byKey(const ValueKey<String>('day_column_2026-12-9')),
        findsOneWidget,
      );
    });

    testWidgets('month view renders 5 vs 6 week rows and clamps day on next', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.month,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              controller: controller,
              firstDayOfWeek: DateTime.monday,
              events: const [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dec 2026 (Mon start): Nov 30 .. Jan 3 => 5 week rows.
      expect(
        find.byKey(const ValueKey<String>('month_week_row_4')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('month_week_row_5')),
        findsNothing,
      );

      // Nov 2026 (Mon start): Oct 26 .. Dec 6 => 6 week rows.
      controller.goToDate(DateTime(2026, 11, 15));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('month_week_row_5')),
        findsOneWidget,
      );

      // Jan 31 -> Feb 28 clamping.
      controller.goToDate(DateTime(2026, 1, 31));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('timegrid_next_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.selectedDate, DateTime(2026, 2, 28));
    });

    testWidgets(
      'month view is readable at 360x640 and shows +N more overflow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final events = List<TimeGridEvent>.generate(5, (i) {
          return TimeGridEvent(
            id: 'm-$i',
            title: 'Event $i',
            start: DateTime(2026, 12, 6, 9 + i, 0),
            end: DateTime(2026, 12, 6, 10 + i, 0),
          );
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: TimeGridCalendar(
                initialView: TimeGridView.month,
                initialDate: DateTime(2026, 12, 6),
                events: events,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final moreFinder = find.byKey(
          const ValueKey<String>('month_more_2026-12-6'),
        );
        expect(moreFinder, findsOneWidget);
        final moreText = tester.widget<Text>(moreFinder).data!;
        final visibleEvents = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('month_event_'),
        );
        final visibleCount = tester.widgetList(visibleEvents).length;
        expect(moreText, '+${5 - visibleCount} more');
      },
    );

    testWidgets('month view fires onDateTap, onEventTap, and onEventCreate', (
      tester,
    ) async {
      DateTime? tappedDate;
      TimeGridEvent? tappedEvent;
      DateTime? createdStart;
      DateTime? createdEnd;

      final event = TimeGridEvent(
        id: 'm-tap',
        title: 'Month Event',
        start: DateTime(2026, 12, 6, 10, 0),
        end: DateTime(2026, 12, 6, 11, 0),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              initialView: TimeGridView.month,
              initialDate: DateTime(2026, 12, 6),
              events: [event],
              onDateTap: (d) => tappedDate = d,
              onEventTap: (e) => tappedEvent = e,
              onEventCreate: (s, e) {
                createdStart = s;
                createdEnd = e;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('month_event_m-tap')));
      await tester.pumpAndSettle();
      expect(tappedEvent, event);

      await tester.tap(
        find.byKey(const ValueKey<String>('month_cell_2026-12-10')),
      );
      await tester.pumpAndSettle();
      expect(tappedDate, DateTime(2026, 12, 10));

      await tester.longPress(
        find.byKey(const ValueKey<String>('month_cell_2026-12-10')),
      );
      await tester.pumpAndSettle();
      expect(createdStart, DateTime(2026, 12, 10, 9, 0));
      expect(createdEnd, DateTime(2026, 12, 10, 9, 30));
    });

    testWidgets(
      'long-press empty slot in timeline fires snapped onEventCreate',
      (tester) async {
        DateTime? createdStart;
        DateTime? createdEnd;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 600,
                height: 800,
                child: TimeGridCalendar(
                  initialView: TimeGridView.day,
                  initialDate: DateTime(2026, 12, 6),
                  startHour: 8,
                  endHour: 18,
                  hourHeight: 60.0,
                  snapInterval: const Duration(minutes: 15),
                  slotInterval: const Duration(minutes: 30),
                  events: const [],
                  showCurrentTimeIndicator: false,
                  onEventCreate: (s, e) {
                    createdStart = s;
                    createdEnd = e;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final colTopLeft = tester.getTopLeft(
          find.byKey(const ValueKey<String>('day_column_2026-12-6')),
        );
        // 10:07 at startHour=8, 60 px/h => dy = 2*60 + 7 = 127 px -> snaps to 10:00.
        await tester.longPressAt(colTopLeft + const Offset(100, 127));
        await tester.pumpAndSettle();

        expect(createdStart, DateTime(2026, 12, 6, 10, 0));
        expect(createdEnd, DateTime(2026, 12, 6, 10, 30));
      },
    );

    testWidgets('renders all-day events in day, threeDay, and week views', (
      tester,
    ) async {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      final allDay = TimeGridEvent(
        id: 'a1',
        title: 'All-Day Summit',
        start: DateTime(2026, 12, 6),
        end: DateTime(2026, 12, 7),
        isAllDay: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TimeGridCalendar(
              controller: controller,
              events: [allDay],
              showCurrentTimeIndicator: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('allday_a1_6')), findsOneWidget);

      controller.setView(TimeGridView.threeDay);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('allday_a1_6')), findsOneWidget);

      controller.setView(TimeGridView.week);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('allday_a1_6')), findsOneWidget);
    });
  });
}
