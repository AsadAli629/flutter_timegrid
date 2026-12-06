@Tags(['golden'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';

void main() {
  testWidgets('Day view light golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(useMaterial3: true),
        home: Scaffold(
          body: TimeGridCalendar(
            initialView: TimeGridView.day,
            initialDate: DateTime(2026, 12, 6),
            startHour: 8,
            endHour: 18,
            showCurrentTimeIndicator: false,
            events: [
              TimeGridEvent(
                id: 'g1',
                title: 'Morning Standup',
                start: DateTime(2026, 12, 6, 9, 0),
                end: DateTime(2026, 12, 6, 10, 0),
              ),
              TimeGridEvent(
                id: 'g2',
                title: 'Design Review',
                start: DateTime(2026, 12, 6, 9, 30),
                end: DateTime(2026, 12, 6, 11, 0),
                color: Colors.teal.shade200,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(TimeGridCalendar),
      matchesGoldenFile('goldens/day_view_light.png'),
    );
  });

  testWidgets('Week view dark golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Scaffold(
          body: TimeGridCalendar(
            initialView: TimeGridView.week,
            initialDate: DateTime(2026, 12, 6),
            startHour: 8,
            endHour: 18,
            showCurrentTimeIndicator: false,
            events: [
              TimeGridEvent(
                id: 'w1',
                title: 'Sprint Planning',
                start: DateTime(2026, 12, 1, 10, 0),
                end: DateTime(2026, 12, 1, 12, 0),
              ),
              TimeGridEvent(
                id: 'w2',
                title: 'Release Prep',
                start: DateTime(2026, 12, 4, 14, 0),
                end: DateTime(2026, 12, 4, 16, 0),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(TimeGridCalendar),
      matchesGoldenFile('goldens/week_view_dark.png'),
    );
  });
}
