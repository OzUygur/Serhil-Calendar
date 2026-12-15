import '../data/models/calendar_event.dart';
import '../data/models/recurrence.dart';

/// Expands events (including recurring series, exceptions and single-instance
/// overrides) into concrete occurrences inside a time window.
class RecurrenceExpander {
  const RecurrenceExpander();

  /// All occurrences that overlap `[from, to)`, sorted by start.
  List<EventOccurrence> expand(Iterable<CalendarEvent> events, DateTime from, DateTime to) {
    final out = <EventOccurrence>[];
    for (final e in events) {
      if (e.deleted) continue;
      if (e.recurrence == null) {
        if (e.start.isBefore(to) && e.end.isAfter(from) || (e.start == from && e.end == from)) {
          out.add(EventOccurrence(e, e.start, e.end));
        }
        continue;
      }
      out.addAll(_expandSeries(e, from, to));
    }
    out.sort((a, b) {
      final c = a.start.compareTo(b.start);
      return c != 0 ? c : b.end.compareTo(a.end);
    });
    return out;
  }

  Iterable<EventOccurrence> _expandSeries(CalendarEvent e, DateTime from, DateTime to) sync* {
    final rule = e.recurrence!;
    final duration = e.duration;
    final excluded = e.exceptions.map((d) => d.millisecondsSinceEpoch).toSet();
    var produced = 0;
    for (final start in occurrenceStarts(e.start, rule)) {
      if (!start.isBefore(to)) break;
      if (rule.until != null && start.isAfter(_endOfDay(rule.until!))) break;
      produced++;
      if (rule.count != null && produced > rule.count!) break;
      final end = start.add(duration);
      if (!end.isAfter(from)) continue;
      if (excluded.contains(start.millisecondsSinceEpoch)) continue;
      yield EventOccurrence(e, start, end);
    }
  }

  static DateTime _endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59);

  /// Infinite, ordered stream of candidate start times for [rule] beginning
  /// at [first]. Callers stop iterating once past their window.
  static Iterable<DateTime> occurrenceStarts(DateTime first, RecurrenceRule rule) sync* {
    final h = first.hour, m = first.minute;
    DateTime at(int y, int mo, int d) => DateTime(y, mo, d, h, m);
    switch (rule.frequency) {
      case RecurrenceFrequency.daily:
        for (var i = 0;; i += rule.interval) {
          yield at(first.year, first.month, first.day + i);
        }
      case RecurrenceFrequency.weekly:
        final days = rule.weekdays.isEmpty ? [first.weekday] : (rule.weekdays.toList()..sort());
        // Monday of the first week.
        final weekStart = DateTime(first.year, first.month, first.day - (first.weekday - 1));
        for (var w = 0;; w += rule.interval) {
          for (final wd in days) {
            final d = at(weekStart.year, weekStart.month, weekStart.day + w * 7 + (wd - 1));
            if (d.isBefore(first)) continue;
            yield d;
          }
        }
      case RecurrenceFrequency.monthly:
        for (var i = 0;; i += rule.interval) {
          final y = first.year + (first.month - 1 + i) ~/ 12;
          final mo = (first.month - 1 + i) % 12 + 1;
          // Skip months that don't have this day (e.g. the 31st).
          if (first.day > _daysInMonth(y, mo)) continue;
          yield at(y, mo, first.day);
        }
      case RecurrenceFrequency.yearly:
        for (var i = 0;; i += rule.interval) {
          final y = first.year + i;
          if (first.month == 2 && first.day == 29 && _daysInMonth(y, 2) < 29) continue;
          yield at(y, first.month, first.day);
        }
    }
  }

  static int _daysInMonth(int y, int m) => DateTime(y, m + 1, 0).day;
}

/// Overlap checks used when saving and when dropping a dragged event.
class ConflictDetector {
  const ConflictDetector();

  /// Occurrences in [existing] that overlap `[start, end)`, ignoring all-day
  /// events and the occurrence identified by [ignoreKey] / [ignoreEventId].
  List<EventOccurrence> conflictsWith(
    DateTime start,
    DateTime end,
    Iterable<EventOccurrence> existing, {
    String? ignoreEventId,
  }) =>
      [
        for (final o in existing)
          if (!o.event.allDay &&
              o.event.id != ignoreEventId &&
              o.event.kind != ReminderKind.prayer &&
              o.overlaps(start, end))
            o,
      ];

  /// Groups of mutually overlapping occurrences (for the "conflicts today"
  /// card and the manager's meeting-conflict resolver).
  List<List<EventOccurrence>> conflictGroups(List<EventOccurrence> occurrences) {
    final timed = occurrences.where((o) => !o.event.allDay).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final groups = <List<EventOccurrence>>[];
    var current = <EventOccurrence>[];
    DateTime? groupEnd;
    for (final o in timed) {
      if (groupEnd != null && o.start.isBefore(groupEnd)) {
        current.add(o);
        if (o.end.isAfter(groupEnd)) groupEnd = o.end;
      } else {
        if (current.length > 1) groups.add(current);
        current = [o];
        groupEnd = o.end;
      }
    }
    if (current.length > 1) groups.add(current);
    return groups;
  }
}
