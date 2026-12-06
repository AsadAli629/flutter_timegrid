import 'package:material_ui/material_ui.dart';

import '../state/example_state.dart';

/// Grouped calendar settings controls (appearance, behavior, stress test).
class SettingsPanel extends StatelessWidget {
  /// Creates a [SettingsPanel].
  const SettingsPanel({super.key, required this.state});

  /// Shared example application state.
  final ExampleState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(title: 'APPEARANCE'),
        const SizedBox(height: 6),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Dark Mode'),
          value: state.isDark,
          onChanged: state.setDark,
        ),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('24-Hour Time'),
          value: state.use24HourFormat,
          onChanged: state.setUse24HourFormat,
        ),
        Row(
          children: [
            const Expanded(child: Text('Locale')),
            DropdownButton<Locale>(
              value: state.locale,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: Locale('en'), child: Text('English')),
                DropdownMenuItem(value: Locale('de'), child: Text('Deutsch')),
                DropdownMenuItem(
                  value: Locale('ar'),
                  child: Text('العربية (RTL)'),
                ),
                DropdownMenuItem(
                  value: Locale('ur'),
                  child: Text('اردو (RTL)'),
                ),
              ],
              onChanged: (loc) {
                if (loc != null) state.setLocale(loc);
              },
            ),
          ],
        ),
        const Divider(height: 20),
        const _SectionHeader(title: 'INTERACTION'),
        const SizedBox(height: 6),
        Row(
          children: [
            const Expanded(child: Text('Snap Interval')),
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              segments: const [
                ButtonSegment(value: 5, label: Text('5m')),
                ButtonSegment(value: 15, label: Text('15m')),
                ButtonSegment(value: 30, label: Text('30m')),
              ],
              selected: {state.snapInterval.inMinutes},
              onSelectionChanged: (sel) {
                state.setSnapInterval(Duration(minutes: sel.first));
              },
            ),
          ],
        ),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Enable Drag'),
          value: state.enableDrag,
          onChanged: state.setEnableDrag,
        ),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Enable Resize'),
          value: state.enableResize,
          onChanged: state.setEnableResize,
        ),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Current-Time Line'),
          value: state.showCurrentTimeIndicator,
          onChanged: state.setShowCurrentTimeIndicator,
        ),
        const Divider(height: 20),
        const _SectionHeader(title: 'PERFORMANCE'),
        const SizedBox(height: 4),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('1,000 Events Stress'),
          subtitle: const Text('Benchmark week dataset'),
          value: state.stress1000,
          onChanged: state.setStress1000,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 11,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}
