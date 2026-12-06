import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timegrid/flutter_timegrid.dart';

void main() {
  group('TimeGridController', () {
    test('initializes with defaults and normalizes initialDate', () {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6, 15, 45),
      );
      addTearDown(controller.dispose);

      expect(controller.selectedDate, DateTime(2026, 12, 6));
      expect(controller.view, TimeGridView.week);
    });

    test('next and previous step according to active view', () {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 1, 31),
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      controller.next();
      expect(controller.selectedDate, DateTime(2026, 2, 1));
      controller.previous();
      expect(controller.selectedDate, DateTime(2026, 1, 31));

      controller.setView(TimeGridView.threeDay);
      controller.next();
      expect(controller.selectedDate, DateTime(2026, 2, 3));
      controller.previous();
      expect(controller.selectedDate, DateTime(2026, 1, 31));

      controller.setView(TimeGridView.week);
      controller.next();
      expect(controller.selectedDate, DateTime(2026, 2, 7));
      controller.previous();
      expect(controller.selectedDate, DateTime(2026, 1, 31));

      controller.setView(TimeGridView.month);
      controller.next();
      expect(controller.selectedDate, DateTime(2026, 2, 28));
      controller.previous();
      expect(controller.selectedDate, DateTime(2026, 1, 28));
    });

    test('notifies listeners only on actual changes and supports today()', () {
      final controller = TimeGridController(
        initialDate: DateTime(2026, 12, 6),
        initialView: TimeGridView.day,
      );
      addTearDown(controller.dispose);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.goToDate(DateTime(2026, 12, 6, 20, 0));
      controller.setView(TimeGridView.day);
      expect(notifications, 0);

      controller.goToDate(DateTime(2026, 12, 7));
      expect(notifications, 1);

      controller.setView(TimeGridView.month);
      expect(notifications, 2);

      controller.today();
      final now = DateTime.now();
      expect(controller.selectedDate, DateTime(now.year, now.month, now.day));
    });
  });
}
