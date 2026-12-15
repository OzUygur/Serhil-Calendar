/// Recurrence rules for repeating events (daily / weekly / monthly / yearly).
///
/// Kept deliberately close to RFC 5545 RRULE semantics so it can be exported
/// to `.ics` files and native device calendars without loss.
enum RecurrenceFrequency { daily, weekly, monthly, yearly }

class RecurrenceRule {
  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.weekdays = const [],
    this.until,
    this.count,
  }) : assert(interval >= 1);

  final RecurrenceFrequency frequency;

  /// Every N days/weeks/months/years.
  final int interval;

  /// For weekly rules: [DateTime.monday] .. [DateTime.sunday].
  /// Empty means "same weekday as the first occurrence".
  final List<int> weekdays;

  /// Inclusive last date on which an occurrence may start.
  final DateTime? until;

  /// Maximum number of occurrences (including the first).
  final int? count;

  // ---- Presets used by the editor ------------------------------------------
  static const daily = RecurrenceRule(frequency: RecurrenceFrequency.daily);
  static const weekly = RecurrenceRule(frequency: RecurrenceFrequency.weekly);
  static const monthly = RecurrenceRule(frequency: RecurrenceFrequency.monthly);
  static const yearly = RecurrenceRule(frequency: RecurrenceFrequency.yearly);
  static const weekdaysOnly = RecurrenceRule(
    frequency: RecurrenceFrequency.weekly,
    weekdays: [1, 2, 3, 4, 5],
  );

  bool get isWeekdaysPreset =>
      frequency == RecurrenceFrequency.weekly &&
      interval == 1 &&
      weekdays.length == 5 &&
      [1, 2, 3, 4, 5].every(weekdays.contains);

  RecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    int? interval,
    List<int>? weekdays,
    DateTime? until,
    int? count,
  }) =>
      RecurrenceRule(
        frequency: frequency ?? this.frequency,
        interval: interval ?? this.interval,
        weekdays: weekdays ?? this.weekdays,
        until: until ?? this.until,
        count: count ?? this.count,
      );

  Map<String, dynamic> toJson() => {
        'freq': frequency.name,
        'interval': interval,
        if (weekdays.isNotEmpty) 'weekdays': weekdays,
        if (until != null) 'until': until!.toIso8601String(),
        if (count != null) 'count': count,
      };

  factory RecurrenceRule.fromJson(Map<String, dynamic> json) => RecurrenceRule(
        frequency: RecurrenceFrequency.values.byName(json['freq'] as String),
        interval: (json['interval'] as num?)?.toInt() ?? 1,
        weekdays: (json['weekdays'] as List?)?.cast<num>().map((e) => e.toInt()).toList() ?? const [],
        until: json['until'] == null ? null : DateTime.parse(json['until'] as String),
        count: (json['count'] as num?)?.toInt(),
      );

  /// RFC 5545 representation, e.g. `FREQ=WEEKLY;INTERVAL=1;BYDAY=MO,WE`.
  String toRRule() {
    const days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    final parts = <String>['FREQ=${frequency.name.toUpperCase()}', 'INTERVAL=$interval'];
    if (weekdays.isNotEmpty) {
      parts.add('BYDAY=${(weekdays.toList()..sort()).map((d) => days[d - 1]).join(',')}');
    }
    if (count != null) parts.add('COUNT=$count');
    if (until != null) {
      final u = until!.toUtc();
      String two(int v) => v.toString().padLeft(2, '0');
      parts.add('UNTIL=${u.year}${two(u.month)}${two(u.day)}T235959Z');
    }
    return parts.join(';');
  }

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule &&
      other.frequency == frequency &&
      other.interval == interval &&
      other.until == until &&
      other.count == count &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.every(weekdays.contains);

  @override
  int get hashCode => Object.hash(frequency, interval, until, count, Object.hashAllUnordered(weekdays));
}
