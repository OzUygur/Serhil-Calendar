import 'recurrence.dart';
import 'syncable.dart';

/// Time-analytics buckets (Work, Study, Family, Health, Rest + Personal).
/// The order is fixed: it is also the order of the categorical chart colours.
enum EventCategory { work, study, family, health, rest, personal }

/// What kind of reminder/alarm an event needs.
enum ReminderKind { general, meeting, medication, birthday, bill, classPeriod, exam, prayer }

/// Bundled alarm tones (see `android/app/src/main/res/raw` and `assets/sounds`).
enum AlarmSound { systemDefault, chime, bell, alarm, adhan }

enum TravelMode { driving, transit, walking, cycling }

class EventLocation {
  const EventLocation({required this.name, this.latitude, this.longitude});
  final String name;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => {'name': name, 'lat': latitude, 'lng': longitude};
  factory EventLocation.fromJson(Map<String, dynamic> j) => EventLocation(
        name: j['name'] as String? ?? '',
        latitude: (j['lat'] as num?)?.toDouble(),
        longitude: (j['lng'] as num?)?.toDouble(),
      );
}

class CalendarEvent implements Syncable {
  CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.notes = '',
    this.allDay = false,
    this.category = EventCategory.personal,
    this.kind = ReminderKind.general,
    this.recurrence,
    this.exceptions = const [],
    this.seriesId,
    this.originalStart,
    this.reminderMinutes = const [10],
    this.alarmSound = AlarmSound.systemDefault,
    this.persistentAlarm = false,
    this.location,
    this.travelMode = TravelMode.driving,
    this.calendarId,
    this.externalId,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  @override
  final String id;
  final String title;
  final String notes;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final EventCategory category;
  final ReminderKind kind;

  /// Non-null for a recurring series.
  final RecurrenceRule? recurrence;

  /// Original start times of series occurrences that were deleted or
  /// replaced by a single-instance override.
  final List<DateTime> exceptions;

  /// For single-instance overrides: the series this instance came from.
  final String? seriesId;

  /// For single-instance overrides: which occurrence of the series it replaces.
  final DateTime? originalStart;

  final List<int> reminderMinutes;
  final AlarmSound alarmSound;
  final bool persistentAlarm;
  final EventLocation? location;
  final TravelMode travelMode;

  /// Shared calendar this event belongs to (`null` = personal).
  final String? calendarId;

  /// Event id in the native device calendar (two-way sync).
  final String? externalId;

  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  Duration get duration => end.difference(start);
  bool get isRecurring => recurrence != null;

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? start,
    DateTime? end,
    bool? allDay,
    EventCategory? category,
    ReminderKind? kind,
    RecurrenceRule? recurrence,
    bool clearRecurrence = false,
    List<DateTime>? exceptions,
    String? seriesId,
    DateTime? originalStart,
    List<int>? reminderMinutes,
    AlarmSound? alarmSound,
    bool? persistentAlarm,
    EventLocation? location,
    bool clearLocation = false,
    TravelMode? travelMode,
    String? calendarId,
    bool clearCalendar = false,
    String? externalId,
    bool? deleted,
  }) =>
      CalendarEvent(
        id: id ?? this.id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        start: start ?? this.start,
        end: end ?? this.end,
        allDay: allDay ?? this.allDay,
        category: category ?? this.category,
        kind: kind ?? this.kind,
        recurrence: clearRecurrence ? null : (recurrence ?? this.recurrence),
        exceptions: exceptions ?? this.exceptions,
        seriesId: seriesId ?? this.seriesId,
        originalStart: originalStart ?? this.originalStart,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        alarmSound: alarmSound ?? this.alarmSound,
        persistentAlarm: persistentAlarm ?? this.persistentAlarm,
        location: clearLocation ? null : (location ?? this.location),
        travelMode: travelMode ?? this.travelMode,
        calendarId: clearCalendar ? null : (calendarId ?? this.calendarId),
        externalId: externalId ?? this.externalId,
        updatedAt: DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'allDay': allDay,
        'category': category.name,
        'kind': kind.name,
        'recurrence': recurrence?.toJson(),
        'exceptions': exceptions.map((e) => e.toIso8601String()).toList(),
        'seriesId': seriesId,
        'originalStart': dateToJson(originalStart),
        'reminders': reminderMinutes,
        'sound': alarmSound.name,
        'persistent': persistentAlarm,
        'location': location?.toJson(),
        'travel': travelMode.name,
        'calendarId': calendarId,
        'externalId': externalId,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        allDay: j['allDay'] as bool? ?? false,
        category: EventCategory.values.asNameMap()[j['category']] ?? EventCategory.personal,
        kind: ReminderKind.values.asNameMap()[j['kind']] ?? ReminderKind.general,
        recurrence: j['recurrence'] == null
            ? null
            : RecurrenceRule.fromJson(Map<String, dynamic>.from(j['recurrence'] as Map)),
        exceptions: (j['exceptions'] as List?)?.map((e) => DateTime.parse(e as String)).toList() ?? const [],
        seriesId: j['seriesId'] as String?,
        originalStart: parseDate(j['originalStart']),
        reminderMinutes: (j['reminders'] as List?)?.cast<num>().map((e) => e.toInt()).toList() ?? const [10],
        alarmSound: AlarmSound.values.asNameMap()[j['sound']] ?? AlarmSound.systemDefault,
        persistentAlarm: j['persistent'] as bool? ?? false,
        location: j['location'] == null
            ? null
            : EventLocation.fromJson(Map<String, dynamic>.from(j['location'] as Map)),
        travelMode: TravelMode.values.asNameMap()[j['travel']] ?? TravelMode.driving,
        calendarId: j['calendarId'] as String?,
        externalId: j['externalId'] as String?,
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}

/// One concrete occurrence of an event on the timeline (recurring series are
/// expanded into many occurrences by `RecurrenceExpander`).
class EventOccurrence {
  const EventOccurrence(this.event, this.start, this.end);
  final CalendarEvent event;
  final DateTime start;
  final DateTime end;

  bool get isFromSeries => event.isRecurring;

  /// Stable key: event id + occurrence start.
  String get key => '${event.id}@${start.toIso8601String()}';

  bool overlaps(DateTime otherStart, DateTime otherEnd) =>
      start.isBefore(otherEnd) && otherStart.isBefore(end);
}
