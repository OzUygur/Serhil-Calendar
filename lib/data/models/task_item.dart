import 'calendar_event.dart';
import 'syncable.dart';

enum TaskPriority { low, medium, high, critical }

enum EisenhowerQuadrant { doNow, schedule, delegate, eliminate }

class TaskItem implements Syncable {
  TaskItem({
    required this.id,
    required this.title,
    this.notes = '',
    this.priority = TaskPriority.medium,
    this.important = false,
    this.urgent = false,
    this.due,
    this.estimateMinutes = 30,
    this.scheduledStart,
    this.goalId,
    this.milestoneId,
    this.assignee,
    this.category = EventCategory.work,
    this.done = false,
    this.completedAt,
    this.focusSessions = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  @override
  final String id;
  final String title;
  final String notes;
  final TaskPriority priority;
  final bool important;
  final bool urgent;
  final DateTime? due;
  final int estimateMinutes;

  /// When the user (or the auto-scheduler) placed the task on the timeline.
  final DateTime? scheduledStart;
  final String? goalId;
  final String? milestoneId;

  /// Manager delegation: who the task is assigned to.
  final String? assignee;
  final EventCategory category;
  final bool done;
  final DateTime? completedAt;
  final int focusSessions;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  DateTime? get scheduledEnd => scheduledStart?.add(Duration(minutes: estimateMinutes));

  EisenhowerQuadrant get quadrant => switch ((urgent, important)) {
        (true, true) => EisenhowerQuadrant.doNow,
        (false, true) => EisenhowerQuadrant.schedule,
        (true, false) => EisenhowerQuadrant.delegate,
        (false, false) => EisenhowerQuadrant.eliminate,
      };

  TaskItem copyWith({
    String? title,
    String? notes,
    TaskPriority? priority,
    bool? important,
    bool? urgent,
    DateTime? due,
    bool clearDue = false,
    int? estimateMinutes,
    DateTime? scheduledStart,
    bool clearSchedule = false,
    String? goalId,
    String? milestoneId,
    String? assignee,
    EventCategory? category,
    bool? done,
    DateTime? completedAt,
    int? focusSessions,
    bool? deleted,
  }) =>
      TaskItem(
        id: id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        priority: priority ?? this.priority,
        important: important ?? this.important,
        urgent: urgent ?? this.urgent,
        due: clearDue ? null : (due ?? this.due),
        estimateMinutes: estimateMinutes ?? this.estimateMinutes,
        scheduledStart: clearSchedule ? null : (scheduledStart ?? this.scheduledStart),
        goalId: goalId ?? this.goalId,
        milestoneId: milestoneId ?? this.milestoneId,
        assignee: assignee ?? this.assignee,
        category: category ?? this.category,
        done: done ?? this.done,
        completedAt: (done == false) ? null : (completedAt ?? this.completedAt),
        focusSessions: focusSessions ?? this.focusSessions,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  TaskItem withQuadrant(EisenhowerQuadrant q) => copyWith(
        urgent: q == EisenhowerQuadrant.doNow || q == EisenhowerQuadrant.delegate,
        important: q == EisenhowerQuadrant.doNow || q == EisenhowerQuadrant.schedule,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'priority': priority.name,
        'important': important,
        'urgent': urgent,
        'due': dateToJson(due),
        'estimate': estimateMinutes,
        'scheduledStart': dateToJson(scheduledStart),
        'goalId': goalId,
        'milestoneId': milestoneId,
        'assignee': assignee,
        'category': category.name,
        'done': done,
        'completedAt': dateToJson(completedAt),
        'focusSessions': focusSessions,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        priority: TaskPriority.values.asNameMap()[j['priority']] ?? TaskPriority.medium,
        important: j['important'] as bool? ?? false,
        urgent: j['urgent'] as bool? ?? false,
        due: parseDate(j['due']),
        estimateMinutes: (j['estimate'] as num?)?.toInt() ?? 30,
        scheduledStart: parseDate(j['scheduledStart']),
        goalId: j['goalId'] as String?,
        milestoneId: j['milestoneId'] as String?,
        assignee: j['assignee'] as String?,
        category: EventCategory.values.asNameMap()[j['category']] ?? EventCategory.work,
        done: j['done'] as bool? ?? false,
        completedAt: parseDate(j['completedAt']),
        focusSessions: (j['focusSessions'] as num?)?.toInt() ?? 0,
        createdAt: parseDate(j['createdAt']),
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}
