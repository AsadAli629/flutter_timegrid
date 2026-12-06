import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

/// Animated segmented view switcher with a sliding glass highlight pill.
///
/// Renders a 2x2 grid of glass chips in standard mode so labels never
/// truncate in narrow sidebars, and a 1x4 icon bar in [compact] mode.
class ViewSwitcher extends StatelessWidget {
  /// Creates a [ViewSwitcher].
  const ViewSwitcher({
    super.key,
    required this.selectedView,
    required this.onChanged,
    this.compact = false,
  });

  /// Currently active [TimeGridView].
  final TimeGridView selectedView;

  /// Called when the user selects a view.
  final ValueChanged<TimeGridView> onChanged;

  /// Hides text labels and renders a single-row icon bar when true.
  final bool compact;

  static const _items = [
    (view: TimeGridView.day, label: 'Day'),
    (view: TimeGridView.threeDay, label: '3 Days'),
    (view: TimeGridView.week, label: 'Week'),
    (view: TimeGridView.month, label: 'Month'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final selectedIndex = _items.indexWhere((e) => e.view == selectedView);

    const padding = 4.0;
    const gap = 4.0;
    const compactHeight = 36.0;
    const gridCellHeight = 34.0;

    final containerColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);

    final highlightDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: isDark
          ? scheme.primary.withValues(alpha: 0.36)
          : Colors.white.withValues(alpha: 0.92),
      border: Border.all(
        color: isDark
            ? scheme.primary.withValues(alpha: 0.55)
            : const Color(0xFFDCE3EF),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

    if (compact) {
      return Container(
        height: compactHeight + padding * 2,
        padding: const EdgeInsets.all(padding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: containerColor,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _items.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: disableAnim
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: selectedIndex * itemWidth,
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: DecoratedBox(decoration: highlightDecoration),
                ),
                Row(
                  children: [
                    for (final item in _items)
                      Expanded(
                        child: _ViewChip(
                          view: item.view,
                          label: item.label,
                          isSelected: item.view == selectedView,
                          showLabel: false,
                          onTap: () => onChanged(item.view),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }

    return Container(
      height: gridCellHeight * 2 + gap + padding * 2,
      padding: const EdgeInsets.all(padding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: containerColor,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = (constraints.maxWidth - gap) / 2;
          final row = selectedIndex ~/ 2;
          final col = selectedIndex % 2;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: disableAnim
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left: col * (cellWidth + gap),
                top: row * (gridCellHeight + gap),
                width: cellWidth,
                height: gridCellHeight,
                child: DecoratedBox(decoration: highlightDecoration),
              ),
              Column(
                children: [
                  SizedBox(
                    height: gridCellHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: _ViewChip(
                            view: _items[0].view,
                            label: _items[0].label,
                            isSelected: _items[0].view == selectedView,
                            showLabel: true,
                            onTap: () => onChanged(_items[0].view),
                          ),
                        ),
                        const SizedBox(width: gap),
                        Expanded(
                          child: _ViewChip(
                            view: _items[1].view,
                            label: _items[1].label,
                            isSelected: _items[1].view == selectedView,
                            showLabel: true,
                            onTap: () => onChanged(_items[1].view),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: gap),
                  SizedBox(
                    height: gridCellHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: _ViewChip(
                            view: _items[2].view,
                            label: _items[2].label,
                            isSelected: _items[2].view == selectedView,
                            showLabel: true,
                            onTap: () => onChanged(_items[2].view),
                          ),
                        ),
                        const SizedBox(width: gap),
                        Expanded(
                          child: _ViewChip(
                            view: _items[3].view,
                            label: _items[3].label,
                            isSelected: _items[3].view == selectedView,
                            showLabel: true,
                            onTap: () => onChanged(_items[3].view),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ViewChip extends StatelessWidget {
  const _ViewChip({
    required this.view,
    required this.label,
    required this.isSelected,
    required this.showLabel,
    required this.onTap,
  });

  final TimeGridView view;
  final String label;
  final bool isSelected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = isSelected ? scheme.primary : scheme.onSurfaceVariant;
    final textColor = isSelected ? scheme.onSurface : scheme.onSurfaceVariant;

    final chip = Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        key: ValueKey<String>('view_switch_${view.name}'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: const Size(15, 15),
                painter: _ViewGlyphPainter(view: view, color: iconColor),
              ),
              if (showLabel) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return showLabel ? chip : Tooltip(message: label, child: chip);
  }
}

class _ViewGlyphPainter extends CustomPainter {
  const _ViewGlyphPainter({required this.view, required this.color});

  final TimeGridView view;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const radius = Radius.circular(1.5);

    switch (view) {
      case TimeGridView.day:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(3, 1.5, size.width - 6, size.height - 3),
            const Radius.circular(2.5),
          ),
          paint,
        );
      case TimeGridView.threeDay:
        const gap = 1.6;
        final colW = (size.width - 2 - gap * 2) / 3;
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(1 + i * (colW + gap), 1.5, colW, size.height - 3),
              radius,
            ),
            paint,
          );
        }
      case TimeGridView.week:
        const gap = 1.0;
        final colW = (size.width - gap * 6) / 7;
        for (var i = 0; i < 7; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(i * (colW + gap), 2, colW, size.height - 4),
              const Radius.circular(0.8),
            ),
            paint,
          );
        }
      case TimeGridView.month:
        const gap = 1.8;
        final cell = (size.width - 2 - gap * 2) / 3;
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  1 + c * (cell + gap),
                  1 + r * (cell + gap),
                  cell,
                  cell,
                ),
                const Radius.circular(1.1),
              ),
              paint,
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(_ViewGlyphPainter oldDelegate) =>
      oldDelegate.view != view || oldDelegate.color != color;
}
