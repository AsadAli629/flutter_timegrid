import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

/// Sample events and 1,000-event stress generator for the example app.
List<TimeGridEvent> buildSampleEvents(DateTime base) {
  return [
    TimeGridEvent(
      id: 'all-day-1',
      title: 'Company Offsite',
      start: base,
      end: DateTime(base.year, base.month, base.day + 1),
      isAllDay: true,
      color: Colors.teal.shade200,
    ),
    TimeGridEvent(
      id: '1',
      title: 'Morning Standup',
      start: base.add(const Duration(hours: 9)),
      end: base.add(const Duration(hours: 11)),
      location: 'Room 3A',
      color: Colors.blue.shade200,
    ),
    TimeGridEvent(
      id: '2',
      title: 'Design Sync',
      start: base.add(const Duration(hours: 9, minutes: 30)),
      end: base.add(const Duration(hours: 10, minutes: 30)),
      location: 'Figma Huddle',
      color: Colors.orange.shade200,
    ),
    TimeGridEvent(
      id: '3',
      title: 'Architecture Review',
      start: base.add(const Duration(hours: 10)),
      end: base.add(const Duration(hours: 12)),
      color: const Color(0xFF1A237E),
    ),
    TimeGridEvent(
      id: '4',
      title: 'Client Demo',
      start: DateTime(base.year, base.month, base.day + 1, 14, 0),
      end: DateTime(base.year, base.month, base.day + 1, 15, 30),
      location: 'Meet Link',
      color: Colors.green.shade200,
    ),
    TimeGridEvent(
      id: '5',
      title: 'Night Deployment',
      start: DateTime(base.year, base.month, base.day + 2, 22, 0),
      end: DateTime(base.year, base.month, base.day + 3, 1, 30),
      color: Colors.deepPurple.shade700,
    ),
  ];
}

/// Generates 1,000 timed events distributed across a 7-day week.
List<TimeGridEvent> buildStressEvents(DateTime base) {
  return List<TimeGridEvent>.generate(1000, (i) {
    final dayOffset = i % 7;
    final minuteOffset = (i * 11) % (18 * 60);
    final start = DateTime(
      base.year,
      base.month,
      base.day + dayOffset,
    ).add(Duration(minutes: minuteOffset));
    return TimeGridEvent(
      id: 'stress-$i',
      title: 'Event $i',
      start: start,
      end: start.add(Duration(minutes: 30 + (i % 3) * 15)),
    );
  });
}
