import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../engine/date_engine.dart';
import '../models/time_grid_view.dart';

/// Controller that manages the active date and [TimeGridView] for a
/// `TimeGridCalendar`.
class TimeGridController extends ChangeNotifier {
  /// Creates a [TimeGridController] initialized to [initialDate] (defaults to
  /// today) and [initialView] (defaults to [TimeGridView.week]).
  TimeGridController({
    DateTime? initialDate,
    TimeGridView initialView = TimeGridView.week,
  }) : _selectedDate = DateEngine.startOfDay(initialDate ?? DateTime.now()),
       _view = initialView;

  DateTime _selectedDate;
  TimeGridView _view;

  /// Currently selected local calendar date (normalized to midnight).
  DateTime get selectedDate => _selectedDate;

  /// Currently active calendar view mode.
  TimeGridView get view => _view;

  /// Navigates to [date] (normalized to local midnight).
  void goToDate(DateTime date) {
    final normalized = DateEngine.startOfDay(date);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  /// Switches the active calendar view to [view].
  void setView(TimeGridView view) {
    if (view == _view) return;
    _view = view;
    notifyListeners();
  }

  /// Advances [selectedDate] by one step according to the active [view].
  void next() {
    _selectedDate = _stepDate(_selectedDate, _view, 1);
    notifyListeners();
  }

  /// Moves [selectedDate] backward by one step according to the active [view].
  void previous() {
    _selectedDate = _stepDate(_selectedDate, _view, -1);
    notifyListeners();
  }

  /// Navigates [selectedDate] to today's local date.
  void today() {
    goToDate(DateTime.now());
  }

  DateTime _stepDate(DateTime date, TimeGridView view, int direction) {
    switch (view) {
      case TimeGridView.day:
        return DateEngine.addDays(date, 1 * direction);
      case TimeGridView.threeDay:
        return DateEngine.addDays(date, 3 * direction);
      case TimeGridView.week:
        return DateEngine.addDays(date, 7 * direction);
      case TimeGridView.month:
        return DateEngine.addMonths(date, 1 * direction);
    }
  }
}
