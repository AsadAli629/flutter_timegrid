import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:flutter_timegrid_example/main.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
    await initializeDateFormatting('ar');
    await initializeDateFormatting('ur');
  });

  group('Example App Showcase', () {
    final fixedDate = DateTime(2026, 12, 6);

    testWidgets('switches between all four views', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(TimeGridExampleApp(initialDate: fixedDate));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey<String>('view_switch_day')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        tester.widget<TimeGridCalendar>(find.byType(TimeGridCalendar)).key,
        const ValueKey<TimeGridView>(TimeGridView.day),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('view_switch_threeDay')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        tester.widget<TimeGridCalendar>(find.byType(TimeGridCalendar)).key,
        const ValueKey<TimeGridView>(TimeGridView.threeDay),
      );

      await tester.tap(find.byKey(const ValueKey<String>('view_switch_month')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        tester.widget<TimeGridCalendar>(find.byType(TimeGridCalendar)).key,
        const ValueKey<TimeGridView>(TimeGridView.month),
      );

      await tester.tap(find.byKey(const ValueKey<String>('view_switch_week')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        tester.widget<TimeGridCalendar>(find.byType(TimeGridCalendar)).key,
        const ValueKey<TimeGridView>(TimeGridView.week),
      );
    });

    testWidgets('creates an event through the editor dialog', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(TimeGridExampleApp(initialDate: fixedDate));
      await tester.pump();

      await tester.tap(find.text('New'));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(
        find.byKey(const ValueKey<String>('editor_title_field')),
        'Glass Demo Sync',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('editor_save_button')),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Glass Demo Sync'), findsOneWidget);
      expect(find.text('Created "Glass Demo Sync"'), findsOneWidget);
    });

    for (final size in const [
      Size(360, 800),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      testWidgets(
        'renders without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(TimeGridExampleApp(initialDate: fixedDate));
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
          expect(find.byType(TimeGridCalendar), findsOneWidget);
        },
      );
    }
  });
}
