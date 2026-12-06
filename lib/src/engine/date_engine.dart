import '../models/time_grid_view.dart';

/// Pure-Dart calendar date math using DST-safe calendar-day arithmetic.
class DateEngine {
  const DateEngine._();

  /// Returns local midnight for [date].
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Adds [days] calendar days to [date] without `Duration(days:)` DST drift.
  static DateTime addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  /// Adds [months] calendar months to [date], clamping the day to the target
  /// month's length (e.g. Jan 31 + 1 month -> Feb 28/29).
  static DateTime addMonths(DateTime date, int months) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = daysInMonth(targetYear, targetMonth);
    final targetDay = date.day > maxDay ? maxDay : date.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  /// Returns whether [year] is a Gregorian leap year.
  static bool isLeapYear(int year) {
    return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
  }

  /// Returns the number of days in [month] (1..12) of [year].
  static int daysInMonth(int year, int month) {
    switch (month) {
      case DateTime.january:
      case DateTime.march:
      case DateTime.may:
      case DateTime.july:
      case DateTime.august:
      case DateTime.october:
      case DateTime.december:
        return 31;
      case DateTime.april:
      case DateTime.june:
      case DateTime.september:
      case DateTime.november:
        return 30;
      case DateTime.february:
        return isLeapYear(year) ? 29 : 28;
      default:
        throw ArgumentError.value(month, 'month', 'Month must be in 1..12.');
    }
  }

  /// Returns whether [a] and [b] fall on the same calendar year, month, and day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns the local midnight of the first day of the week containing [date].
  static DateTime startOfWeek(
    DateTime date, {
    int firstDayOfWeek = DateTime.monday,
  }) {
    _validateWeekday(firstDayOfWeek);
    final normalized = startOfDay(date);
    final offset = (normalized.weekday - firstDayOfWeek + 7) % 7;
    return addDays(normalized, -offset);
  }

  /// Returns the exclusive local midnight after the week containing [date].
  static DateTime endOfWeekExclusive(
    DateTime date, {
    int firstDayOfWeek = DateTime.monday,
  }) {
    return addDays(startOfWeek(date, firstDayOfWeek: firstDayOfWeek), 7);
  }

  /// Returns the 7 local-midnight dates for the week containing [date].
  static List<DateTime> daysInWeek(
    DateTime date, {
    int firstDayOfWeek = DateTime.monday,
  }) {
    final start = startOfWeek(date, firstDayOfWeek: firstDayOfWeek);
    return List<DateTime>.generate(7, (i) => addDays(start, i));
  }

  /// Returns 3 consecutive local-midnight dates starting at [date].
  static List<DateTime> daysInThreeDay(DateTime date) {
    final start = startOfDay(date);
    return List<DateTime>.generate(3, (i) => addDays(start, i));
  }

  /// Returns local midnight of the first day of [date]'s month.
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Returns the exclusive local midnight of the first day of the next month.
  static DateTime endOfMonthExclusive(DateTime date) {
    return DateTime(date.year, date.month + 1, 1);
  }

  /// Returns all local-midnight dates displayed in the month grid for
  /// [monthDate], aligned to complete weeks starting on [firstDayOfWeek].
  static List<DateTime> monthGridDays(
    DateTime monthDate, {
    int firstDayOfWeek = DateTime.monday,
  }) {
    _validateWeekday(firstDayOfWeek);
    final firstOfMonth = startOfMonth(monthDate);
    final lastOfMonth = DateTime(
      monthDate.year,
      monthDate.month,
      daysInMonth(monthDate.year, monthDate.month),
    );
    final gridStart = startOfWeek(firstOfMonth, firstDayOfWeek: firstDayOfWeek);
    final gridEndExclusive = endOfWeekExclusive(
      lastOfMonth,
      firstDayOfWeek: firstDayOfWeek,
    );

    final days = <DateTime>[];
    var current = gridStart;
    while (current.isBefore(gridEndExclusive)) {
      days.add(current);
      current = addDays(current, 1);
    }
    return days;
  }

  /// Returns the inclusive [start] and exclusive [end] local-midnight bounds
  /// for [view] centered on [selectedDate].
  static ({DateTime start, DateTime end}) visibleRange(
    DateTime selectedDate,
    TimeGridView view, {
    int firstDayOfWeek = DateTime.monday,
  }) {
    final normalized = startOfDay(selectedDate);
    switch (view) {
      case TimeGridView.day:
        return (start: normalized, end: addDays(normalized, 1));
      case TimeGridView.threeDay:
        return (start: normalized, end: addDays(normalized, 3));
      case TimeGridView.week:
        final start = startOfWeek(normalized, firstDayOfWeek: firstDayOfWeek);
        return (start: start, end: addDays(start, 7));
      case TimeGridView.month:
        final grid = monthGridDays(normalized, firstDayOfWeek: firstDayOfWeek);
        return (start: grid.first, end: addDays(grid.last, 1));
    }
  }

  static void _validateWeekday(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw ArgumentError.value(
        weekday,
        'firstDayOfWeek',
        'Weekday must be between 1 (Monday) and 7 (Sunday).',
      );
    }
  }
}
