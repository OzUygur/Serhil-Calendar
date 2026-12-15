import '../data/models/calendar_event.dart';
import '../data/models/task_item.dart';

class TimeBlock {
  const TimeBlock(this.start, this.end);
  final DateTime start;
  final DateTime end;
  Duration get length => end.difference(start);
  @override
  String toString() => 'TimeBlock($start → $end)';
}

class ScheduledTask {
  const ScheduledTask(this.task, this.start, this.end);
  final TaskItem task;
  final DateTime start;
  final DateTime end;
}

class SchedulePlan {
  const SchedulePlan(this.placed, this.unplaced);
  final List<ScheduledTask> placed;
  final List<TaskItem> unplaced;
}

/// "AI" smart auto-scheduling: a deterministic heuristic planner.
///
/// 1. Builds the user's free blocks inside working hours from the busy
///    occurrences (events, prayer blocks, already-scheduled tasks), keeping a
///    small buffer around each busy block.
/// 2. Ranks pending tasks by urgency score (deadline proximity, priority,
///    Eisenhower quadrant).
/// 3. Places each task first-fit into the earliest block that ends before its
///    deadline; long tasks may be split into ≥25-minute chunks.
class AutoScheduler {
  const AutoScheduler({
    this.dayStartHour = 8,
    this.dayEndHour = 21,
    this.bufferMinutes = 10,
    this.minChunkMinutes = 25,
    this.horizonDays = 7,
  });

  final int dayStartHour;
  final int dayEndHour;
  final int bufferMinutes;
  final int minChunkMinutes;
  final int horizonDays;

  /// Free blocks between [from] and `from + horizonDays`.
  List<TimeBlock> freeBlocks(DateTime from, List<EventOccurrence> busy) {
    final blocks = <TimeBlock>[];
    final buffer = Duration(minutes: bufferMinutes);
    final timedBusy = busy.where((o) => !o.event.allDay).toList()..sort((a, b) => a.start.compareTo(b.start));
    for (var d = 0; d < horizonDays; d++) {
      final day = DateTime(from.year, from.month, from.day + d);
      var cursor = DateTime(day.year, day.month, day.day, dayStartHour);
      final dayEnd = DateTime(day.year, day.month, day.day, dayEndHour);
      if (cursor.isBefore(from)) cursor = _roundUp(from);
      for (final o in timedBusy) {
        final s = o.start.subtract(buffer), e = o.end.add(buffer);
        if (!e.isAfter(cursor) || !s.isBefore(dayEnd)) continue;
        if (s.isAfter(cursor)) blocks.add(TimeBlock(cursor, s));
        if (e.isAfter(cursor)) cursor = e;
      }
      if (dayEnd.isAfter(cursor)) blocks.add(TimeBlock(cursor, dayEnd));
    }
    return blocks.where((b) => b.length.inMinutes >= minChunkMinutes).toList();
  }

  static DateTime _roundUp(DateTime t) {
    final extra = (15 - t.minute % 15) % 15;
    return DateTime(t.year, t.month, t.day, t.hour, t.minute + extra);
  }

  /// Higher = schedule sooner.
  double score(TaskItem t, DateTime now) {
    var s = t.priority.index * 10.0;
    if (t.urgent) s += 15;
    if (t.important) s += 20;
    if (t.due != null) {
      final hours = t.due!.difference(now).inMinutes / 60;
      s += hours <= 0 ? 100 : 100 / (1 + hours / 12);
    }
    return s;
  }

  SchedulePlan plan({
    required DateTime now,
    required List<TaskItem> tasks,
    required List<EventOccurrence> busy,
  }) {
    final pending = tasks.where((t) => !t.done && t.scheduledStart == null && !t.deleted).toList()
      ..sort((a, b) => score(b, now).compareTo(score(a, now)));
    final blocks = freeBlocks(now, busy).map((b) => [b.start, b.end]).toList();
    final placed = <ScheduledTask>[];
    final unplaced = <TaskItem>[];

    for (final task in pending) {
      var remaining = task.estimateMinutes;
      final chunks = <ScheduledTask>[];
      final snapshot = blocks.map((b) => [...b]).toList();
      for (final b in blocks) {
        if (remaining <= 0) break;
        final available = b[1].difference(b[0]).inMinutes;
        if (available < minChunkMinutes && available < remaining) continue;
        final take = remaining <= available ? remaining : available;
        // Don't leave a useless sliver of a task for later.
        if (take < remaining && remaining - take < minChunkMinutes) continue;
        final end = b[0].add(Duration(minutes: take));
        if (task.due != null && end.isAfter(task.due!)) break;
        chunks.add(ScheduledTask(task, b[0], end));
        b[0] = end.add(Duration(minutes: bufferMinutes ~/ 2));
        if (b[0].isAfter(b[1])) b[0] = b[1];
        remaining -= take;
      }
      if (remaining <= 0) {
        placed.addAll(chunks);
      } else {
        // Roll back partially consumed blocks.
        for (var i = 0; i < blocks.length; i++) {
          blocks[i] = snapshot[i];
        }
        unplaced.add(task);
      }
    }
    placed.sort((a, b) => a.start.compareTo(b.start));
    return SchedulePlan(placed, unplaced);
  }
}
