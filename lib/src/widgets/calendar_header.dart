import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../models/time_grid_view.dart';
import '../theme/time_grid_theme_data.dart';

/// Default navigation header for `TimeGridCalendar`.
class CalendarHeader extends StatelessWidget {
  /// Creates a [CalendarHeader].
  const CalendarHeader({
    super.key,
    required this.selectedDate,
    required this.view,
    required this.theme,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    this.localeName,
  });

  /// Currently selected date.
  final DateTime selectedDate;

  /// Active calendar view.
  final TimeGridView view;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Callback for the previous button.
  final VoidCallback onPrevious;

  /// Callback for the next button.
  final VoidCallback onNext;

  /// Callback for the today button.
  final VoidCallback onToday;

  /// Optional locale tag for date formatting.
  final String? localeName;

  @override
  Widget build(BuildContext context) {
    final title = _formatTitle();
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      color: theme.headerBackgroundColor ?? theme.surfaceColor,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Today',
            child: TextButton(
              key: const ValueKey<String>('timegrid_today_button'),
              onPressed: onToday,
              child: const Text('Today'),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('timegrid_prev_button'),
            tooltip: 'Previous',
            onPressed: onPrevious,
            icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
          ),
          IconButton(
            key: const ValueKey<String>('timegrid_next_button'),
            tooltip: 'Next',
            onPressed: onNext,
            icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                key: const ValueKey<String>('timegrid_header_title'),
                style: theme.headerTextStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTitle() {
    switch (view) {
      case TimeGridView.day:
        return DateFormat.yMMMEd(localeName).format(selectedDate);
      case TimeGridView.threeDay:
      case TimeGridView.week:
      case TimeGridView.month:
        return DateFormat.yMMMM(localeName).format(selectedDate);
    }
  }
}
