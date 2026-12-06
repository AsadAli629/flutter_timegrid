import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'dialogs/event_details.dart';
import 'dialogs/event_editor.dart';
import 'state/example_state.dart';
import 'widgets/animated_backdrop.dart';
import 'widgets/empty_calendar_state.dart';
import 'widgets/glass_app_bar.dart';
import 'widgets/glass_card.dart';
import 'widgets/settings_panel.dart';
import 'widgets/sidebar.dart';
import 'widgets/view_switcher.dart';

/// Responsive glassmorphism showcase page for `flutter_timegrid`.
class ExampleHomePage extends StatefulWidget {
  /// Creates an [ExampleHomePage].
  const ExampleHomePage({super.key, required this.state});

  /// Shared application state.
  final ExampleState state;

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  ExampleState get _state => widget.state;

  void _showUndoToast(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        content: GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: () {
                  _state.undoLastChange();
                  messenger.hideCurrentSnackBar();
                },
                child: const Text('Undo'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateEditor([DateTime? start, DateTime? end]) async {
    final base = _state.controller.selectedDate;
    final defaultStart =
        start ?? DateTime(base.year, base.month, base.day, 10, 0);
    final defaultEnd = end ?? defaultStart.add(const Duration(minutes: 60));

    final result = await showEventEditor(
      context,
      initialStart: defaultStart,
      initialEnd: defaultEnd,
      newId: _state.allocateId(),
    );
    if (result?.event == null || !mounted) return;
    _state.addEvent(result!.event!);
    _showUndoToast('Created "${result.event!.title}"');
  }

  Future<void> _openEditEditor(TimeGridEvent event) async {
    final result = await showEventEditor(
      context,
      existing: event,
      initialStart: event.start,
      initialEnd: event.end,
      newId: event.id,
    );
    if (result == null || !mounted) return;
    if (result.deleted) {
      _state.deleteEvent(event);
      _showUndoToast('Deleted "${event.title}"');
    } else if (result.event != null) {
      _state.updateEvent(event, result.event!);
      _showUndoToast('Updated "${result.event!.title}"');
    }
  }

  Future<void> _openEventDetails(TimeGridEvent event) async {
    final action = await showEventDetailsPopover(
      context,
      event: event,
      locale: _state.locale,
      use24h: _state.use24HourFormat,
    );
    if (!mounted || action == null) return;
    if (action == EventDetailsAction.edit) {
      await _openEditEditor(event);
    } else if (action == EventDetailsAction.delete) {
      _state.deleteEvent(event);
      _showUndoToast('Deleted "${event.title}"');
    }
  }

  void _openPhoneSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(12),
        child: GlassCard(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(child: SettingsPanel(state: _state)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final calendarTheme = AppTheme.timeGridTheme(theme);

    return ListenableBuilder(
      listenable: Listenable.merge([_state, _state.controller]),
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final isWide = width >= 900;
        final isPhone = width < 600;
        final sidebarWidth = width >= 1180 ? 276.0 : 252.0;

        // Near-solid calendar container (no BackdropFilter over grid).
        final calendarSurface = Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: isDark
                ? const Color(0xFF121426).withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.96),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : const Color(0xFFDCE3EF),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: AnimatedSwitcher(
            duration: disableAnim
                ? Duration.zero
                : const Duration(milliseconds: 250),
            child: TimeGridCalendar(
              key: ValueKey<TimeGridView>(_state.controller.view),
              controller: _state.controller,
              events: _state.filteredEvents,
              theme: calendarTheme,
              locale: _state.locale,
              use24HourFormat: _state.use24HourFormat,
              snapInterval: _state.snapInterval,
              enableDrag: _state.enableDrag,
              enableResize: _state.enableResize,
              showCurrentTimeIndicator: _state.showCurrentTimeIndicator,
              headerBuilder: (_, _, _, _, _, _) => const SizedBox.shrink(),
              emptyStateBuilder: (_, _, _) =>
                  EmptyCalendarState(onCreateTap: () => _openCreateEditor()),
              onEventTap: _openEventDetails,
              onEventCreate: _openCreateEditor,
              onEventUpdate: (oldEvent, newEvent) {
                _state.updateEvent(
                  oldEvent,
                  newEvent,
                  reason: 'Moved "${newEvent.title}"',
                );
                _showUndoToast('Updated "${newEvent.title}"');
              },
            ),
          ),
        );

        return Directionality(
          textDirection: _state.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: AnimatedBackdrop(
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: Colors.transparent,
              drawer: isWide
                  ? null
                  : Drawer(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: ExampleSidebar(state: _state),
                        ),
                      ),
                    ),
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(isPhone ? 6 : 10),
                  child: Stack(
                    children: [
                      Row(
                        children: [
                          if (isWide) ...[
                            SizedBox(
                              width: sidebarWidth,
                              child: ExampleSidebar(state: _state),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              children: [
                                GlassAppBar(
                                  selectedDate: _state.controller.selectedDate,
                                  view: _state.controller.view,
                                  locale: _state.locale,
                                  compact: isPhone,
                                  onPrevious: _state.controller.previous,
                                  onNext: _state.controller.next,
                                  onToday: _state.controller.today,
                                  onOpenDrawer: (!isWide && !isPhone)
                                      ? () => _scaffoldKey.currentState
                                            ?.openDrawer()
                                      : null,
                                  onOpenSettings: isPhone
                                      ? _openPhoneSettings
                                      : null,
                                  onCreateTap: isPhone
                                      ? null
                                      : () => _openCreateEditor(),
                                ),
                                if (!isWide && !isPhone) ...[
                                  const SizedBox(height: 8),
                                  GlassCard(
                                    padding: const EdgeInsets.all(4),
                                    borderRadius: 12,
                                    child: ViewSwitcher(
                                      selectedView: _state.controller.view,
                                      onChanged: _state.controller.setView,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Expanded(child: calendarSurface),
                                if (isPhone) const SizedBox(height: 60),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (isPhone)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Row(
                            children: [
                              Expanded(
                                child: GlassCard(
                                  padding: const EdgeInsets.all(4),
                                  borderRadius: 14,
                                  child: ViewSwitcher(
                                    selectedView: _state.controller.view,
                                    onChanged: _state.controller.setView,
                                    compact: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GlassCard(
                                padding: EdgeInsets.zero,
                                borderRadius: 14,
                                child: IconButton(
                                  key: const ValueKey<String>(
                                    'phone_create_fab',
                                  ),
                                  tooltip: 'New Event',
                                  icon: const Icon(Icons.add_rounded, size: 26),
                                  onPressed: () => _openCreateEditor(),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
