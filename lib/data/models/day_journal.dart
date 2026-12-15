import 'syncable.dart';

/// One line of the "most important today" list.
class PlannerItem {
  const PlannerItem({required this.text, this.done = false});
  final String text;
  final bool done;

  PlannerItem copyWith({String? text, bool? done}) => PlannerItem(text: text ?? this.text, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'text': text, 'done': done};
  factory PlannerItem.fromJson(Map<String, dynamic> j) =>
      PlannerItem(text: j['text'] as String? ?? '', done: j['done'] as bool? ?? false);
}

/// The paper-planner page for one day: top priorities, gratitude, notes and
/// a learning summary. The record id is the day key (`yyyy-mm-dd`) so the same
/// day edited on two devices merges into one page.
class DayJournal implements Syncable {
  DayJournal({
    required this.id,
    this.priorities = const [],
    this.gratitude = const [],
    this.notes = '',
    this.learning = '',
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory DayJournal.empty(String dayKey) => DayJournal(id: dayKey, updatedAt: DateTime(1970));

  static const maxPriorities = 5;
  static const gratitudeLines = 3;

  @override
  final String id;
  final List<PlannerItem> priorities;
  final List<String> gratitude;

  /// "Don't forget" notepad.
  final String notes;

  /// What I learned today (study summary).
  final String learning;
  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  bool get isEmpty =>
      priorities.every((p) => p.text.trim().isEmpty) &&
      gratitude.every((g) => g.trim().isEmpty) &&
      notes.trim().isEmpty &&
      learning.trim().isEmpty;

  List<PlannerItem> get activePriorities => [for (final p in priorities) if (p.text.trim().isNotEmpty) p];

  DayJournal copyWith({
    List<PlannerItem>? priorities,
    List<String>? gratitude,
    String? notes,
    String? learning,
    bool? deleted,
    DateTime? updatedAt,
  }) =>
      DayJournal(
        id: id,
        priorities: priorities ?? this.priorities,
        gratitude: gratitude ?? this.gratitude,
        notes: notes ?? this.notes,
        learning: learning ?? this.learning,
        updatedAt: updatedAt ?? DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'priorities': priorities.map((p) => p.toJson()).toList(),
        'gratitude': gratitude,
        'notes': notes,
        'learning': learning,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory DayJournal.fromJson(Map<String, dynamic> j) => DayJournal(
        id: j['id'] as String,
        priorities: (j['priorities'] as List? ?? const [])
            .map((p) => PlannerItem.fromJson(Map<String, dynamic>.from(p as Map)))
            .toList(),
        gratitude: (j['gratitude'] as List? ?? const []).map((g) => '$g').toList(),
        notes: j['notes'] as String? ?? '',
        learning: j['learning'] as String? ?? '',
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}
