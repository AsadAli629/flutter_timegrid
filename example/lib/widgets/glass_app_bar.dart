import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_card.dart';

/// Top glassmorphic navigation bar with animated date title and controls.
class GlassAppBar extends StatelessWidget {
  /// Creates a [GlassAppBar].
  const GlassAppBar({
    super.key,
    required this.selectedDate,
    required this.view,
    required this.locale,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    this.onOpenDrawer,
    this.onOpenSettings,
    this.onCreateTap,
    this.compact = false,
  });

  /// Currently selected calendar date.
  final DateTime selectedDate;

  /// Active calendar view.
  final TimeGridView view;

  /// Active locale for title formatting.
  final Locale locale;

  /// Navigates backward.
  final VoidCallback onPrevious;

  /// Navigates forward.
  final VoidCallback onNext;

  /// Jumps to today.
  final VoidCallback onToday;

  /// Optional drawer button callback (medium screens).
  final VoidCallback? onOpenDrawer;

  /// Optional settings sheet callback (phone screens).
  final VoidCallback? onOpenSettings;

  /// Optional create-event button callback (wide/medium screens).
  final VoidCallback? onCreateTap;

  /// Uses a compact phone layout (title + Today + settings) when true.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final localeTag = locale.toLanguageTag();
    final title = view == TimeGridView.day
        ? DateFormat.yMMMEd(localeTag).format(selectedDate)
        : DateFormat.yMMMM(localeTag).format(selectedDate);
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final scheme = Theme.of(context).colorScheme;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: 14,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = compact || constraints.maxWidth < 420;
          return Row(
            children: [
              if (onOpenDrawer != null) ...[
                GlassIconButton(
                  icon: Icons.menu_rounded,
                  tooltip: 'Menu',
                  onPressed: onOpenDrawer!,
                ),
                const SizedBox(width: 8),
              ],
              if (!isCompact) ...[
                GlassIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous',
                  onPressed: onPrevious,
                ),
                const SizedBox(width: 6),
                GlassIconButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Next',
                  onPressed: onNext,
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onToday,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(
                      color: scheme.primary.withValues(alpha: 0.45),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Today'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AnimatedSwitcher(
                  duration: disableAnim
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) {
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    );
                  },
                  child: Align(
                    key: ValueKey<String>(title),
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ),
              ),
              if (isCompact) ...[
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: onToday,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: BorderSide(
                      color: scheme.primary.withValues(alpha: 0.45),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Today'),
                ),
              ],
              if (onCreateTap != null && !isCompact) ...[
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onCreateTap,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
              if (onOpenSettings != null) ...[
                const SizedBox(width: 8),
                GlassIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: 'Settings',
                  onPressed: onOpenSettings!,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
