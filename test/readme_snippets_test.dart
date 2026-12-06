import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Compiles every code snippet shown in README.md against the real public API.
void main() {
  testWidgets('README snippets compile and instantiate cleanly', (
    tester,
  ) async {
    await initializeDateFormatting('de');

    final controller = TimeGridController(
      initialDate: DateTime(2026, 12, 6),
      initialView: TimeGridView.week,
    );
    addTearDown(controller.dispose);

    final event = TimeGridEvent(
      id: 'standup-1',
      title: 'Daily Standup',
      start: DateTime(2026, 12, 6, 9, 0),
      end: DateTime(2026, 12, 6, 9, 30),
      location: 'Room 3A',
      metadata: const {'team': 'mobile'},
    );
    var events = [event];

    controller.next();
    controller.previous();
    controller.today();
    controller.setView(TimeGridView.month);
    controller.goToDate(DateTime(2026, 12, 25));

    // Day, Three-Day, Week, Month, Builder, and Theme snippets.
    final widgets = <Widget>[
      TimeGridCalendar(
        initialView: TimeGridView.day,
        initialDate: DateTime(2026, 12, 6),
        events: events,
        onEventTap: (e) => debugPrint(e.title),
      ),
      TimeGridCalendar(
        initialView: TimeGridView.threeDay,
        events: events,
        startHour: 7,
        endHour: 21,
      ),
      TimeGridCalendar(
        initialView: TimeGridView.week,
        events: events,
        firstDayOfWeek: DateTime.monday,
        minColumnWidth: 120,
      ),
      TimeGridCalendar(
        initialView: TimeGridView.month,
        events: events,
        onDateTap: (date) => controller.goToDate(date),
        onEventTap: (e) => debugPrint(e.title),
      ),
      TimeGridCalendar(
        controller: controller,
        events: events,
        snapInterval: const Duration(minutes: 15),
        minEventDuration: const Duration(minutes: 15),
        onEventCreate: (start, end) {
          events = [
            ...events,
            TimeGridEvent(
              id: 'new-${events.length}',
              title: 'New Event',
              start: start,
              end: end,
            ),
          ];
        },
        onEventUpdate: (oldEvent, newEvent) {
          events = [
            for (final e in events)
              if (e.id == oldEvent.id) newEvent else e,
          ];
        },
      ),
      TimeGridCalendar(
        events: events,
        eventBuilder: (context, ev, size, isSelected, isDragging) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: ev.color ?? Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Text(ev.title)),
          );
        },
      ),
      TimeGridCalendar(
        events: events,
        theme: const TimeGridThemeData(
          eventSpacing: 2.0,
          timeLabelWidth: 64.0,
          hourHeight: 72.0,
          eventBorderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    ];

    expect(widgets, hasLength(7));
  });
}
