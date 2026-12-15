import 'calendar_event.dart';
import 'syncable.dart';

class Milestone {
  const Milestone({required this.id, required this.title, this.due, this.done = false});
  final String id;
  final String title;
  final DateTime? due;
  final bool done;

  Milestone copyWith({String? title, DateTime? due, bool? done}) =>
      Milestone(id: id, title: title ?? this.title, due: due ?? this.due, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'due': dateToJson(due), 'done': done};
  factory Milestone.fromJson(Map<String, dynamic> j) => Milestone(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        due: parseDate(j['due']),
        done: j['done'] as bool? ?? false,
      );
}

/// A long-term goal (or, for managers, a project) broken into milestones and
/// linked tasks.
class Goal implements Syncable {
  Goal({
    required this.id,
    required this.title,
    this.description = '',
    this.category = EventCategory.personal,
    this.targetDate,
    this.milestones = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deleted = false,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  @override
  final String id;
  final String title;
  final String description;
  final EventCategory category;
  final DateTime? targetDate;
  final List<Milestone> milestones;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  /// Progress 0..1, combining milestones and linked tasks with equal weight
  /// per item. A goal with no items has 0 progress.
  double progress({int linkedTasks = 0, int linkedTasksDone = 0}) {
    final total = milestones.length + linkedTasks;
    if (total == 0) return 0;
    final done = milestones.where((m) => m.done).length + linkedTasksDone;
    return done / total;
  }

  Milestone? get nextMilestone {
    final open = milestones.where((m) => !m.done).toList()
      ..sort((a, b) => (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)));
    return open.isEmpty ? null : open.first;
  }

  Goal copyWith({
    String? title,
    String? description,
    EventCategory? category,
    DateTime? targetDate,
    List<Milestone>? milestones,
    bool? deleted,
  }) =>
      Goal(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        targetDate: targetDate ?? this.targetDate,
        milestones: milestones ?? this.milestones,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'targetDate': dateToJson(targetDate),
        'milestones': milestones.map((m) => m.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        description: j['description'] as String? ?? '',
        category: EventCategory.values.asNameMap()[j['category']] ?? EventCategory.personal,
        targetDate: parseDate(j['targetDate']),
        milestones: (j['milestones'] as List? ?? const [])
            .map((m) => Milestone.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList(),
        createdAt: parseDate(j['createdAt']),
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}
