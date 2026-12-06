import 'package:material_ui/material_ui.dart';

/// Horizontal current-time indicator line with leading dot.
class CurrentTimeIndicator extends StatelessWidget {
  /// Creates a [CurrentTimeIndicator].
  const CurrentTimeIndicator({
    super.key,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.color,
  });

  /// First visible hour (`0..23`).
  final int startHour;

  /// Exclusive end hour (`1..24`).
  final int endHour;

  /// Pixel height per hour.
  final double hourHeight;

  /// Line and dot color.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final nowMin = now.hour * 60.0 + now.minute;
    final visibleStartMin = startHour * 60.0;
    final visibleEndMin = endHour * 60.0;
    if (nowMin < visibleStartMin || nowMin > visibleEndMin) {
      return const SizedBox.shrink();
    }

    final top = ((nowMin - visibleStartMin) / 60.0) * hourHeight;

    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            Expanded(child: Container(height: 1.5, color: color)),
          ],
        ),
      ),
    );
  }
}
