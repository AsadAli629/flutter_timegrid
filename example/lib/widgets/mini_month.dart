import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Compact interactive month picker that drives `TimeGridController`.
class MiniMonthPicker extends StatefulWidget {
  /// Creates a [MiniMonthPicker].
  const MiniMonthPicker({
    super.key,
    required this.selectedDate,
    required this.locale,
    required this.onDateSelected,
  });

  /// Currently selected date.
  final DateTime selectedDate;

  /// Active formatting locale.
  final Locale locale;

  /// Called when the user taps a day cell.
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<MiniMonthPicker> createState() => _MiniMonthPickerState();
}

class _MiniMonthPickerState extends State<MiniMonthPicker> {
  late DateTime _displayMonth;

  @override
  void initState() {
    super.initState();
    _displayMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      1,
    );
  }

  @override
  void didUpdateWidget(covariant MiniMonthPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month) {
      _displayMonth = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tag = widget.locale.toLanguageTag();
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final firstOfMonth = DateTime(_displayMonth.year, _displayMonth.month, 1);
    final startOffset = (firstOfMonth.weekday - DateTime.monday + 7) % 7;
    final gridStart = DateTime(
      firstOfMonth.year,
      firstOfMonth.month,
      1 - startOffset,
    );
    final days = List<DateTime>.generate(
      42,
      (i) => DateTime(gridStart.year, gridStart.month, gridStart.day + i),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMMMM(tag).format(_displayMonth),
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 18),
              visualDensity: VisualDensity.compact,
              onPressed: () {
                setState(() {
                  _displayMonth = DateTime(
                    _displayMonth.year,
                    _displayMonth.month - 1,
                    1,
                  );
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
              visualDensity: VisualDensity.compact,
              onPressed: () {
                setState(() {
                  _displayMonth = DateTime(
                    _displayMonth.year,
                    _displayMonth.month + 1,
                    1,
                  );
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat.E(tag).format(days[i]).substring(0, 1),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var w = 0; w < 6; w++)
          Row(
            children: [
              for (var d = 0; d < 7; d++)
                _buildDay(days[w * 7 + d], today, scheme),
            ],
          ),
      ],
    );
  }

  Widget _buildDay(DateTime day, DateTime today, ColorScheme scheme) {
    final isCurrentMonth = day.month == _displayMonth.month;
    final isSelected =
        day.year == widget.selectedDate.year &&
        day.month == widget.selectedDate.month &&
        day.day == widget.selectedDate.day;
    final isToday =
        day.year == today.year &&
        day.month == today.month &&
        day.day == today.day;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => widget.onDateSelected(day),
        child: Container(
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSelected
                ? scheme.primary
                : (isToday ? scheme.primary.withValues(alpha: 0.16) : null),
          ),
          child: Text(
            '${day.day}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: isSelected || isToday
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: isSelected
                  ? scheme.onPrimary
                  : isToday
                  ? scheme.primary
                  : isCurrentMonth
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}
