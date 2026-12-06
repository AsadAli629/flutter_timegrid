import 'package:flutter_timegrid/flutter_timegrid.dart';

import '../app_theme.dart';

/// Builds ~30 realistic events spread across several weeks around [today].
List<TimeGridEvent> buildRealisticSampleEvents(DateTime today) {
  final p = AppTheme.eventPalette;
  DateTime at(int dayOffset, int hour, [int minute = 0]) {
    return DateTime(
      today.year,
      today.month,
      today.day + dayOffset,
      hour,
      minute,
    );
  }

  return [
    // All-day events
    TimeGridEvent(
      id: 'allday-1',
      title: 'Product Launch Week',
      start: at(0, 0),
      end: at(2, 0),
      isAllDay: true,
      color: p[2],
      description: 'Cross-team rollout milestone.',
    ),
    TimeGridEvent(
      id: 'allday-2',
      title: 'Design System Summit',
      start: at(4, 0),
      end: at(5, 0),
      isAllDay: true,
      color: p[3],
    ),
    TimeGridEvent(
      id: 'allday-3',
      title: 'Q4 Planning Deadline',
      start: at(-3, 0),
      end: at(-2, 0),
      isAllDay: true,
      color: p[4],
    ),

    // Overlapping trio today (classic A/B/C overlap)
    TimeGridEvent(
      id: 'ev-1',
      title: 'Engineering Standup',
      start: at(0, 9, 0),
      end: at(0, 11, 0),
      location: 'Room 3A',
      color: p[0],
      description: 'Daily sync and sprint blockers.',
    ),
    TimeGridEvent(
      id: 'ev-2',
      title: 'Design Critique',
      start: at(0, 9, 30),
      end: at(0, 10, 30),
      location: 'Figma Huddle',
      color: p[5],
    ),
    TimeGridEvent(
      id: 'ev-3',
      title: 'API Architecture Review',
      start: at(0, 10, 0),
      end: at(0, 12, 0),
      location: 'Boardroom',
      color: p[1],
    ),
    TimeGridEvent(
      id: 'ev-4',
      title: 'Lunch & Walk',
      start: at(0, 12, 30),
      end: at(0, 13, 30),
      color: p[6],
    ),
    TimeGridEvent(
      id: 'ev-5',
      title: 'Customer Interview',
      start: at(0, 15, 0),
      end: at(0, 16, 0),
      location: 'Meet Link',
      color: p[3],
    ),
    TimeGridEvent(
      id: 'ev-6',
      title: 'Evening Run',
      start: at(0, 18, 0),
      end: at(0, 19, 0),
      location: 'Riverside Park',
      color: p[2],
    ),

    // Cross-midnight deployment
    TimeGridEvent(
      id: 'ev-night',
      title: 'Nightly Release Window',
      start: at(1, 22, 0),
      end: at(2, 1, 30),
      location: 'Cloud Ops',
      color: p[3],
      description: 'Automated rollout and telemetry check.',
    ),

    // Upcoming & past week events
    TimeGridEvent(
      id: 'ev-7',
      title: 'Morning Yoga',
      start: at(1, 7, 30),
      end: at(1, 8, 30),
      color: p[6],
    ),
    TimeGridEvent(
      id: 'ev-8',
      title: '1:1 with Sarah',
      start: at(1, 10, 0),
      end: at(1, 10, 45),
      location: 'Cafe Pod',
      color: p[0],
    ),
    TimeGridEvent(
      id: 'ev-9',
      title: 'Accessibility Audit',
      start: at(1, 11, 0),
      end: at(1, 12, 30),
      color: p[4],
    ),
    TimeGridEvent(
      id: 'ev-10',
      title: 'Client Demo',
      start: at(1, 14, 0),
      end: at(1, 15, 30),
      location: 'Zoom',
      color: p[1],
    ),
    TimeGridEvent(
      id: 'ev-11',
      title: 'Sprint Retro',
      start: at(2, 9, 30),
      end: at(2, 11, 0),
      location: 'Studio B',
      color: p[5],
    ),
    TimeGridEvent(
      id: 'ev-12',
      title: 'Performance Profiling',
      start: at(2, 10, 15),
      end: at(2, 11, 45),
      color: p[0],
    ),
    TimeGridEvent(
      id: 'ev-13',
      title: 'Strength Training',
      start: at(2, 17, 30),
      end: at(2, 18, 30),
      color: p[6],
    ),
    TimeGridEvent(
      id: 'ev-14',
      title: 'Security Patch Deadline',
      start: at(3, 9, 0),
      end: at(3, 10, 0),
      color: p[4],
    ),
    TimeGridEvent(
      id: 'ev-15',
      title: 'Roadmap Sync',
      start: at(3, 13, 0),
      end: at(3, 14, 30),
      location: 'Room 2C',
      color: p[1],
    ),
    TimeGridEvent(
      id: 'ev-16',
      title: 'Coffee Chat',
      start: at(-1, 10, 0),
      end: at(-1, 10, 45),
      color: p[5],
    ),
    TimeGridEvent(
      id: 'ev-17',
      title: 'Code Review',
      start: at(-1, 14, 0),
      end: at(-1, 15, 30),
      color: p[0],
    ),
    TimeGridEvent(
      id: 'ev-18',
      title: 'Team Lunch',
      start: at(-2, 12, 0),
      end: at(-2, 13, 15),
      location: 'Bistro',
      color: p[2],
    ),
    TimeGridEvent(
      id: 'ev-19',
      title: 'Release Dry Run',
      start: at(5, 11, 0),
      end: at(5, 12, 30),
      color: p[3],
    ),
    TimeGridEvent(
      id: 'ev-20',
      title: 'Weekend Hike',
      start: at(6, 8, 0),
      end: at(6, 11, 30),
      location: 'Ridge Trail',
      color: p[6],
    ),
    TimeGridEvent(
      id: 'ev-21',
      title: 'Next Week Kickoff',
      start: at(7, 9, 30),
      end: at(7, 10, 30),
      color: p[0],
    ),
    TimeGridEvent(
      id: 'ev-22',
      title: 'Design Handoff',
      start: at(8, 13, 30),
      end: at(8, 15, 0),
      color: p[5],
    ),
    TimeGridEvent(
      id: 'ev-23',
      title: 'Board Deck Prep',
      start: at(10, 10, 0),
      end: at(10, 12, 0),
      color: p[4],
    ),
    TimeGridEvent(
      id: 'ev-24',
      title: 'Monthly All-Hands',
      start: at(14, 15, 0),
      end: at(14, 16, 0),
      location: 'Main Hall',
      color: p[1],
    ),
  ];
}

/// Generates 1,000 timed events distributed across a 7-day week.
List<TimeGridEvent> buildStressEvents(DateTime base) {
  final p = AppTheme.eventPalette;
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
      color: p[i % p.length],
    );
  });
}
