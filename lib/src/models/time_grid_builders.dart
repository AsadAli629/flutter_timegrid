import 'package:flutter/widgets.dart';

import 'time_grid_event.dart';
import 'time_grid_view.dart';

/// Builder for custom event cards inside `TimeGridCalendar`.
typedef TimeGridEventBuilder = Widget Function(
  BuildContext context,
  TimeGridEvent event,
  Size size,
  bool isSelected,
  bool isDragging,
);

/// Builder for a custom calendar navigation header.
typedef TimeGridHeaderBuilder = Widget Function(
  BuildContext context,
  DateTime selectedDate,
  TimeGridView view,
  VoidCallback onPrevious,
  VoidCallback onNext,
  VoidCallback onToday,
);

/// Builder for custom date cells in Month view.
typedef TimeGridDateCellBuilder = Widget Function(
  BuildContext context,
  DateTime date,
  List<TimeGridEvent> events,
  bool isCurrentMonth,
  bool isToday,
  bool isSelected,
);

/// Builder shown when the visible range contains no events.
typedef TimeGridEmptyStateBuilder = Widget Function(
  BuildContext context,
  TimeGridView view,
  DateTime selectedDate,
);
