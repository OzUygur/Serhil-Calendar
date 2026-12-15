import 'syncable.dart';

/// Built-in habit icons (stored by key so they survive sync).
enum HabitIcon { study, exercise, water, reading, prayer, sleep, walk, custom }

class Habit implements Syncable {
  Habit({
    required this.id,
    required this.name,
    this.icon = HabitIcon.custom,
    this.target = 1,
    this.completions = const {},
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  @override
  final String id;
  final String name;
  final HabitIcon icon;

  /// Check-ins per day needed to complete the habit (e.g. 8 glasses of water).
  final int target;

  /// `yyyy-mm-dd` → number of check-ins that day.
  final Map<String, int> completions;
  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int countOn(DateTime day) => completions[dayKey(day)] ?? 0;

  double progressOn(DateTime day) => (countOn(day) / target).clamp(0, 1).toDouble();

  bool doneOn(DateTime day) => countOn(day) >= target;

  /// Consecutive completed days ending today (or yesterday if today is not
  /// yet complete, so a streak doesn't "break" in the morning).
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!doneOn(day)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (doneOn(day)) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }

  /// Share of the last [days] days on which the habit was completed.
  double completionRate(DateTime today, {int days = 7}) {
    var done = 0;
    for (var i = 0; i < days; i++) {
      if (doneOn(DateTime(today.year, today.month, today.day - i))) done++;
    }
    return done / days;
  }

  Habit checkIn(DateTime day, {int delta = 1}) {
    final key = dayKey(day);
    final next = Map<String, int>.from(completions);
    final value = ((next[key] ?? 0) + delta).clamp(0, target);
    if (value == 0) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    return copyWith(completions: next);
  }

  Habit copyWith({String? name, HabitIcon? icon, int? target, Map<String, int>? completions, bool? deleted}) => Habit(
        id: id,
        name: name ?? this.name,
        icon: icon ?? this.icon,
        target: target ?? this.target,
        completions: completions ?? this.completions,
        updatedAt: DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon.name,
        'target': target,
        'completions': completions,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        icon: HabitIcon.values.asNameMap()[j['icon']] ?? HabitIcon.custom,
        target: (j['target'] as num?)?.toInt() ?? 1,
        completions: Map<String, dynamic>.from(j['completions'] as Map? ?? const {})
            .map((k, v) => MapEntry(k, (v as num).toInt())),
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}
