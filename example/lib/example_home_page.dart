import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

import 'event_dialog.dart';
import 'sample_events.dart';

/// Interactive example home page with view switcher, dark mode, 12h/24h,
/// locale/RTL toggles, 1,000-event stress toggle, and create/edit dialogs.
class ExampleHomePage extends StatefulWidget {
  /// Creates an [ExampleHomePage].
  const ExampleHomePage({
    super.key,
    required this.isDark,
    required this.onToggleDark,
  });

  /// Whether dark theme is currently active.
  final bool isDark;

  /// Callback to toggle light/dark mode.
  final ValueChanged<bool> onToggleDark;

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  late final TimeGridController _controller;
  late List<TimeGridEvent> _events;
  bool _use24h = false;
  bool _stress1000 = false;
  Locale _locale = const Locale('en');
  int _nextId = 10;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _controller = TimeGridController(
      initialDate: today,
      initialView: TimeGridView.week,
    );
    _events = buildSampleEvents(today);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isRtl =>
      _locale.languageCode == 'ar' || _locale.languageCode == 'ur';

  void _toggle1000Events(bool enabled) {
    final base = _controller.selectedDate;
    setState(() {
      _stress1000 = enabled;
      _events = enabled ? buildStressEvents(base) : buildSampleEvents(base);
    });
  }

  Future<void> _handleEventTap(TimeGridEvent event) async {
    final updated = await showEventEditorDialog(
      context,
      existing: event,
      initialStart: event.start,
      initialEnd: event.end,
      newId: event.id,
    );
    if (updated == null || !mounted) return;
    setState(() {
      _events = [
        for (final e in _events)
          if (e.id == event.id) updated else e,
      ];
    });
  }

  Future<void> _handleEventCreate(DateTime start, DateTime end) async {
    final created = await showEventEditorDialog(
      context,
      initialStart: start,
      initialEnd: end,
      newId: 'created-${_nextId++}',
    );
    if (created == null || !mounted) return;
    setState(() {
      _events = [..._events, created];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('flutter_timegrid'),
          actions: [
            FilterChip(
              label: const Text('1,000'),
              selected: _stress1000,
              onSelected: _toggle1000Events,
            ),
            const SizedBox(width: 6),
            FilterChip(
              label: const Text('24h'),
              selected: _use24h,
              onSelected: (v) => setState(() => _use24h = v),
            ),
            const SizedBox(width: 6),
            DropdownButton<Locale>(
              value: _locale,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: Locale('en'), child: Text('EN')),
                DropdownMenuItem(value: Locale('de'), child: Text('DE')),
                DropdownMenuItem(value: Locale('ar'), child: Text('AR (RTL)')),
                DropdownMenuItem(value: Locale('ur'), child: Text('UR (RTL)')),
              ],
              onChanged: (loc) {
                if (loc != null) setState(() => _locale = loc);
              },
            ),
            IconButton(
              tooltip: 'Toggle dark mode',
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => widget.onToggleDark(!widget.isDark),
            ),
            SegmentedButton<TimeGridView>(
              segments: const [
                ButtonSegment(value: TimeGridView.day, label: Text('Day')),
                ButtonSegment(
                  value: TimeGridView.threeDay,
                  label: Text('3-Day'),
                ),
                ButtonSegment(value: TimeGridView.week, label: Text('Week')),
                ButtonSegment(value: TimeGridView.month, label: Text('Month')),
              ],
              selected: {_controller.view},
              onSelectionChanged: (selection) {
                setState(() => _controller.setView(selection.first));
              },
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: TimeGridCalendar(
          controller: _controller,
          events: _events,
          locale: _locale,
          use24HourFormat: _use24h,
          onEventTap: _handleEventTap,
          onEventCreate: _handleEventCreate,
          onEventUpdate: (oldEvent, newEvent) {
            setState(() {
              _events = [
                for (final e in _events)
                  if (e.id == oldEvent.id) newEvent else e,
              ];
            });
          },
        ),
      ),
    );
  }
}
