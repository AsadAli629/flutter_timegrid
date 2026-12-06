import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../state/example_state.dart';
import 'glass_card.dart';
import 'mini_month.dart';
import 'settings_panel.dart';
import 'view_switcher.dart';

/// Left glassmorphic sidebar containing mini month picker, view switcher,
/// color filter chips, and calendar settings.
class ExampleSidebar extends StatefulWidget {
  /// Creates an [ExampleSidebar].
  const ExampleSidebar({super.key, required this.state});

  /// Shared example state.
  final ExampleState state;

  @override
  State<ExampleSidebar> createState() => _ExampleSidebarState();
}

class _ExampleSidebarState extends State<ExampleSidebar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final state = widget.state;

    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 14,
      child: Scrollbar(
        controller: _scrollController,
        thickness: 3.5,
        radius: const Radius.circular(4),
        child: ListView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: scheme.primary.withValues(alpha: 0.14),
                  ),
                  child: Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'flutter_timegrid',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'One calendar. Multiple views. Complete control.',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          height: 1.25,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const _SidebarSectionHeader(title: 'VIEW'),
            const SizedBox(height: 6),
            ViewSwitcher(
              selectedView: state.controller.view,
              onChanged: state.controller.setView,
            ),
            const Divider(height: 20),
            const _SidebarSectionHeader(title: 'CALENDAR'),
            const SizedBox(height: 6),
            MiniMonthPicker(
              selectedDate: state.controller.selectedDate,
              locale: state.locale,
              onDateSelected: state.controller.goToDate,
            ),
            const Divider(height: 20),
            const _SidebarSectionHeader(title: 'COLOR FILTERS'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final color in AppTheme.eventPalette)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => state.toggleColorFilter(color),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            state.selectedColorValues.contains(color.toARGB32())
                            ? color
                            : color.withValues(alpha: 0.22),
                        border: Border.all(color: color, width: 2),
                      ),
                      child:
                          state.selectedColorValues.contains(color.toARGB32())
                          ? const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const Divider(height: 20),
            SettingsPanel(state: state),
          ],
        ),
      ),
    );
  }
}

class _SidebarSectionHeader extends StatelessWidget {
  const _SidebarSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      title,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 11,
        color: scheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}
