import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/time_grid_theme_data.dart';

/// Vertical hour-label gutter for timeline views.
class TimelineGutter extends StatelessWidget {
  /// Creates a [TimelineGutter].
  const TimelineGutter({
    super.key,
    required this.width,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.use24HourFormat,
    required this.theme,
    this.localeName,
  });

  /// Fixed width of the time gutter.
  final double width;

  /// First visible hour (`0..23`).
  final int startHour;

  /// Exclusive end hour (`1..24`).
  final int endHour;

  /// Pixel height per hour.
  final double hourHeight;

  /// Whether to format hours in 24-hour format.
  final bool use24HourFormat;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Optional locale tag for `intl` formatting.
  final String? localeName;

  @override
  Widget build(BuildContext context) {
    final totalHours = endHour - startHour;
    final timelineHeight = totalHours * hourHeight;
    return SizedBox(
      width: width,
      height: timelineHeight,
      child: Stack(
        children: [
          for (var i = 0; i < totalHours; i++)
            Positioned(
              top: i * hourHeight,
              left: 0,
              right: 8,
              child: Text(
                _formatHour(startHour + i),
                textAlign: TextAlign.right,
                style: theme.timeLabelTextStyle,
              ),
            ),
        ],
      ),
    );
  }

  String _formatHour(int hour) {
    final dt = DateTime(2026, 1, 1, hour % 24);
    if (use24HourFormat) {
      return DateFormat.Hm(localeName).format(dt);
    }
    return DateFormat.j(localeName).format(dt);
  }
}

/// Horizontal hour and slot divider lines across the timeline grid.
class TimelineGridLines extends StatelessWidget {
  /// Creates a [TimelineGridLines].
  const TimelineGridLines({
    super.key,
    required this.width,
    required this.startHour,
    required this.endHour,
    required this.slotInterval,
    required this.hourHeight,
    required this.theme,
  });

  /// Total width of all day columns.
  final double width;

  /// First visible hour (`0..23`).
  final int startHour;

  /// Exclusive end hour (`1..24`).
  final int endHour;

  /// Visual grid subdivision interval.
  final Duration slotInterval;

  /// Pixel height per hour.
  final double hourHeight;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  @override
  Widget build(BuildContext context) {
    final totalHours = endHour - startHour;
    final timelineHeight = totalHours * hourHeight;
    final slotsPerHour = 60 / slotInterval.inMinutes;
    final slotHeight = hourHeight / slotsPerHour;
    final totalSlots = (totalHours * slotsPerHour).round();

    return SizedBox(
      width: width,
      height: timelineHeight,
      child: Stack(
        children: [
          for (var s = 0; s < totalSlots; s++)
            Positioned(
              top: s * slotHeight,
              left: 0,
              right: 0,
              child: Divider(
                height: 1,
                thickness: (s % slotsPerHour == 0) ? 1 : 0.5,
                color: (s % slotsPerHour == 0)
                    ? theme.gridLineColor
                    : theme.halfHourLineColor,
              ),
            ),
        ],
      ),
    );
  }
}
