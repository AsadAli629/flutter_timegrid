import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/sample_events.dart';

/// Holds all interactive state for the example app using a simple
/// [ChangeNotifier] with zero external state-management packages.
class ExampleState extends ChangeNotifier {
  /// Creates [ExampleState] seeded with realistic sample events around today.
  ExampleState({DateTime? initialDate}) {
    final now = initialDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    controller = TimeGridController(
      initialDate: today,
      initialView: TimeGridView.week,
    );
    _events = buildRealisticSampleEvents(today);
  }

  /// Calendar navigation and view controller.
  late final TimeGridController controller;

  late List<TimeGridEvent> _events;
  List<TimeGridEvent>? _undoSnapshot;
  String? _lastUndoMessage;

  bool _isDark = false;
  bool _use24HourFormat = false;
  Locale _locale = const Locale('en');
  Duration _snapInterval = const Duration(minutes: 15);
  bool _enableDrag = true;
  bool _enableResize = true;
  bool _showCurrentTimeIndicator = true;
  bool _stress1000 = false;
  final Set<int> _selectedColorValues = {
    for (final c in AppTheme.eventPalette) c.toARGB32(),
  };
  int _nextId = 100;

  /// All events currently stored in the example app.
  List<TimeGridEvent> get allEvents => _events;

  /// Filtered events matching the active color-filter chips.
  List<TimeGridEvent> get filteredEvents {
    if (_stress1000 ||
        _selectedColorValues.length == AppTheme.eventPalette.length) {
      return _events;
    }
    return [
      for (final e in _events)
        if (e.color == null ||
            _selectedColorValues.contains(e.color!.toARGB32()))
          e,
    ];
  }

  /// Whether dark mode is enabled.
  bool get isDark => _isDark;

  /// Whether 24-hour time formatting is forced.
  bool get use24HourFormat => _use24HourFormat;

  /// Active formatting locale.
  Locale get locale => _locale;

  /// Whether the active locale is right-to-left.
  bool get isRtl =>
      _locale.languageCode == 'ar' || _locale.languageCode == 'ur';

  /// Active snapping interval.
  Duration get snapInterval => _snapInterval;

  /// Whether drag-to-move is enabled.
  bool get enableDrag => _enableDrag;

  /// Whether edge-resize is enabled.
  bool get enableResize => _enableResize;

  /// Whether the current-time indicator line is visible.
  bool get showCurrentTimeIndicator => _showCurrentTimeIndicator;

  /// Whether the 1,000-event stress dataset is active.
  bool get stress1000 => _stress1000;

  /// Active color filter set (ARGB32 values).
  Set<int> get selectedColorValues => _selectedColorValues;

  /// Last action description for undo toast.
  String? get lastUndoMessage => _lastUndoMessage;

  /// Allocates a unique event id for newly created events.
  String allocateId() => 'custom-${_nextId++}';

  /// Toggles light/dark mode.
  void setDark(bool value) {
    if (_isDark == value) return;
    _isDark = value;
    notifyListeners();
  }

  /// Toggles 12h/24h formatting.
  void setUse24HourFormat(bool value) {
    if (_use24HourFormat == value) return;
    _use24HourFormat = value;
    notifyListeners();
  }

  /// Changes the active locale.
  void setLocale(Locale value) {
    if (_locale == value) return;
    _locale = value;
    notifyListeners();
  }

  /// Changes the drag/resize/create snap interval.
  void setSnapInterval(Duration value) {
    if (_snapInterval == value) return;
    _snapInterval = value;
    notifyListeners();
  }

  /// Toggles drag-to-move.
  void setEnableDrag(bool value) {
    if (_enableDrag == value) return;
    _enableDrag = value;
    notifyListeners();
  }

  /// Toggles edge-resize.
  void setEnableResize(bool value) {
    if (_enableResize == value) return;
    _enableResize = value;
    notifyListeners();
  }

  /// Toggles the current-time indicator.
  void setShowCurrentTimeIndicator(bool value) {
    if (_showCurrentTimeIndicator == value) return;
    _showCurrentTimeIndicator = value;
    notifyListeners();
  }

  /// Toggles a color filter chip.
  void toggleColorFilter(Color color) {
    final key = color.toARGB32();
    if (_selectedColorValues.contains(key)) {
      if (_selectedColorValues.length > 1) {
        _selectedColorValues.remove(key);
      }
    } else {
      _selectedColorValues.add(key);
    }
    notifyListeners();
  }

  /// Toggles the 1,000-event stress dataset.
  void setStress1000(bool enabled) {
    _stress1000 = enabled;
    final base = controller.selectedDate;
    _events = enabled
        ? buildStressEvents(base)
        : buildRealisticSampleEvents(base);
    _undoSnapshot = null;
    notifyListeners();
  }

  /// Adds a new event and records an undo snapshot.
  void addEvent(TimeGridEvent event) {
    _undoSnapshot = List<TimeGridEvent>.of(_events);
    _lastUndoMessage = 'Created "${event.title}"';
    _events = [..._events, event];
    notifyListeners();
  }

  /// Replaces an existing event and records an undo snapshot.
  void updateEvent(
    TimeGridEvent oldEvent,
    TimeGridEvent newEvent, {
    String? reason,
  }) {
    _undoSnapshot = List<TimeGridEvent>.of(_events);
    _lastUndoMessage = reason ?? 'Updated "${newEvent.title}"';
    _events = [
      for (final e in _events)
        if (e.id == oldEvent.id) newEvent else e,
    ];
    notifyListeners();
  }

  /// Deletes an event from the example's list and records an undo snapshot.
  void deleteEvent(TimeGridEvent event) {
    _undoSnapshot = List<TimeGridEvent>.of(_events);
    _lastUndoMessage = 'Deleted "${event.title}"';
    _events = [
      for (final e in _events)
        if (e.id != event.id) e,
    ];
    notifyListeners();
  }

  /// Restores the event list from the last undo snapshot, if available.
  void undoLastChange() {
    final snapshot = _undoSnapshot;
    if (snapshot == null) return;
    _events = snapshot;
    _undoSnapshot = null;
    _lastUndoMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
