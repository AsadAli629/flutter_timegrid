import 'package:material_ui/material_ui.dart';

/// Friendly icon-and-shape illustration shown when the visible range has no
/// matching events.
class EmptyCalendarState extends StatelessWidget {
  /// Creates an [EmptyCalendarState].
  const EmptyCalendarState({super.key, required this.onCreateTap});

  /// Action to create a new event.
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    scheme.primary.withValues(alpha: 0.20),
                    scheme.tertiary.withValues(alpha: 0.16),
                  ],
                ),
              ),
              child: Icon(
                Icons.event_available_rounded,
                size: 44,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Clear schedule',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'No events match this range. Long-press any slot or tap below to add one.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreateTap,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create Event'),
            ),
          ],
        ),
      ),
    );
  }
}
