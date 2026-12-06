import 'package:material_ui/material_ui.dart';

import '../models/time_grid_event.dart';
import '../theme/time_grid_theme_data.dart';
import '../utils/color_contrast.dart';

/// All-day event strip displayed above the hourly grid.
class AllDayStrip extends StatelessWidget {
  /// Creates an [AllDayStrip].
  const AllDayStrip({
    super.key,
    required this.days,
    required this.columnWidth,
    required this.allDayByDay,
    required this.theme,
    this.onEventTap,
  });

  /// Visible days in column order.
  final List<DateTime> days;

  /// Width of each day column.
  final double columnWidth;

  /// Pre-filtered all-day events keyed by local-midnight date.
  final Map<DateTime, List<TimeGridEvent>> allDayByDay;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Called when an all-day event pill is tapped.
  final void Function(TimeGridEvent event)? onEventTap;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        theme.gridLineColor ?? Theme.of(context).colorScheme.outlineVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in days)
          Container(
            width: columnWidth,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: borderColor, width: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final event in allDayByDay[day] ?? const <TimeGridEvent>[])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Semantics(
                      button: true,
                      label: _semanticLabel(event),
                      child: InkWell(
                        key: ValueKey<String>('allday_${event.id}_${day.day}'),
                        onTap: onEventTap != null
                            ? () => onEventTap!(event)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: event.color ?? theme.eventDefaultColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            event.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: event.color != null
                                ? (theme.eventTitleTextStyle?.copyWith(
                                        color:
                                            ColorContrast.contrastingTextColor(
                                              event.color!,
                                            ),
                                      ) ??
                                      TextStyle(
                                        color:
                                            ColorContrast.contrastingTextColor(
                                              event.color!,
                                            ),
                                      ))
                                : theme.eventTitleTextStyle,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String _semanticLabel(TimeGridEvent event) {
    final location = event.location;
    if (location != null && location.isNotEmpty) {
      return '${event.title}, All day, $location';
    }
    return '${event.title}, All day';
  }
}
