import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

/// An immutable calendar event using local wall-clock [DateTime] values.
///
/// Timed events (`isAllDay == false`) require `end.isAfter(start)`.
/// All-day events (`isAllDay == true`) use date-only semantics: [start] and
/// [end] are normalized to local midnight, with [end] exclusive and strictly
/// after [start].
@immutable
class TimeGridEvent {
  /// Creates a validated, immutable [TimeGridEvent].
  TimeGridEvent({
    required this.id,
    required this.title,
    required DateTime start,
    required DateTime end,
    this.isAllDay = false,
    this.color,
    this.location,
    this.description,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) : start = isAllDay ? DateTime(start.year, start.month, start.day) : start,
       end = isAllDay ? DateTime(end.year, end.month, end.day) : end,
       metadata = Map<String, Object?>.unmodifiable(metadata) {
    if (!this.end.isAfter(this.start)) {
      throw ArgumentError.value(
        end,
        'end',
        isAllDay
            ? 'All-day event end date ($end) must be after start date ($start).'
            : 'Event end ($end) must be after start ($start).',
      );
    }
  }

  /// Unique identifier for this event.
  final String id;

  /// Display title of the event.
  final String title;

  /// Inclusive local start date and time (normalized to midnight if [isAllDay]).
  final DateTime start;

  /// Exclusive local end date and time (normalized to midnight if [isAllDay]).
  final DateTime end;

  /// Whether this event spans whole calendar days rather than specific hours.
  final bool isAllDay;

  /// Optional accent color for the event card.
  final Color? color;

  /// Optional location label for the event.
  final String? location;

  /// Optional description text for the event.
  final String? description;

  /// Arbitrary immutable metadata associated with the event.
  final Map<String, Object?> metadata;

  /// Total duration between [start] and [end].
  Duration get duration => end.difference(start);

  /// Returns a copy of this event with the specified fields replaced.
  TimeGridEvent copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    bool? isAllDay,
    Color? color,
    String? location,
    String? description,
    Map<String, Object?>? metadata,
  }) {
    return TimeGridEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      isAllDay: isAllDay ?? this.isAllDay,
      color: color ?? this.color,
      location: location ?? this.location,
      description: description ?? this.description,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TimeGridEvent) return false;
    return other.id == id &&
        other.title == title &&
        other.start == start &&
        other.end == end &&
        other.isAllDay == isAllDay &&
        other.color == color &&
        other.location == location &&
        other.description == description &&
        _mapEquals(other.metadata, metadata);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    start,
    end,
    isAllDay,
    color,
    location,
    description,
    _mapHash(metadata),
  );
}

bool _mapEquals(Map<String, Object?> a, Map<String, Object?> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

int _mapHash(Map<String, Object?> map) {
  return Object.hashAllUnordered(
    map.entries.map((e) => Object.hash(e.key, e.value)),
  );
}
