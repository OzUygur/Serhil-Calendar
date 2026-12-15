import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../services/auto_scheduler.dart';
import '../../services/hijri_service.dart';
import '../../services/integrations_service.dart';
import '../../services/notification_service.dart';
import '../../services/prayer_service.dart';
import '../../services/quick_add_parser.dart';
import '../../services/recurrence_expander.dart';
import '../../services/voice_input_service.dart';
import '../../services/weather_commute_service.dart';
import '../models/app_settings.dart';
import '../models/calendar_event.dart';
import '../models/day_journal.dart';
import '../models/goal.dart';
import '../models/habit.dart';
import '../models/shared_calendar.dart';
import '../models/syncable.dart';
import '../models/task_item.dart';
import '../store/json_store.dart';
import '../sync/http_sync_backend.dart';
import '../sync/sync_engine.dart';

const uuid = Uuid();
String newId() => uuid.v4();

// ---- infrastructure (overridden in main / tests) ------------------------------
final jsonStoreProvider = Provider<JsonStore>((ref) => MemoryJsonStore());
/// The signed-in account (null = local only, nothing leaves the device).
class Account {
  const Account({required this.server, required this.token, required this.email, this.name = ''});
  final String server;
  final String token;
  final String email;
  final String name;

  Map<String, dynamic> toJson() => {'server': server, 'token': token, 'email': email, 'name': name};
  static Account? fromJson(Map<String, dynamic>? j) => j == null || j['token'] == null
      ? null
      : Account(server: j['server'] as String, token: j['token'] as String, email: j['email'] as String, name: j['name'] as String? ?? '');
}

class AccountNotifier extends Notifier<Account?> {
  @override
  Account? build() => Account.fromJson(ref.read(jsonStoreProvider).readDoc('account'));

  Future<void> set(Account? account) async {
    await ref.read(jsonStoreProvider).writeDoc('account', account?.toJson() ?? {});
    state = account;
  }
}

final accountProvider = NotifierProvider<AccountNotifier, Account?>(AccountNotifier.new);

/// Cloud backend for the signed-in account; null when signed out.
final syncBackendProvider = Provider<SyncBackend?>((ref) {
  final a = ref.watch(accountProvider);
  return a == null ? null : HttpSyncBackend(baseUrl: a.server, token: a.token);
});

final syncLedgerProvider = Provider<SyncLedger>((ref) => SyncLedger(ref.watch(jsonStoreProvider)));
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
final voiceInputProvider = Provider<VoiceInputService>((ref) => VoiceInputService());
final weatherServiceProvider = Provider<WeatherService>((ref) => WeatherService());
final commuteServiceProvider = Provider<CommuteService>((ref) => const CommuteService());
final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) => HomeWidgetService());
final deviceCalendarProvider = Provider<DeviceCalendarSync>((ref) => DeviceCalendarSync());
final prayerServiceProvider = Provider<PrayerService>((ref) => const PrayerService());
final hijriServiceProvider = Provider<HijriService>((ref) => const HijriService());
final holidayServiceProvider = Provider<HolidayService>((ref) => HolidayService(hijri: ref.watch(hijriServiceProvider)));
final quickAddParserProvider = Provider<QuickAddParser>((ref) => const QuickAddParser());
final expanderProvider = Provider<RecurrenceExpander>((ref) => const RecurrenceExpander());
final conflictDetectorProvider = Provider<ConflictDetector>((ref) => const ConflictDetector());

// ---- settings ----------------------------------------------------------------------
class SettingsNotifier extends Notifier<AppSettings> {
  static const _key = 'settings';

  @override
  AppSettings build() {
    final json = ref.read(jsonStoreProvider).readDoc(_key);
    return json == null ? const AppSettings() : AppSettings.fromJson(json);
  }

  void update(AppSettings Function(AppSettings s) change) {
    state = change(state);
    ref.read(jsonStoreProvider).writeDoc(_key, state.toJson());
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

final autoSchedulerProvider = Provider<AutoScheduler>((ref) {
  final s = ref.watch(settingsProvider);
  return AutoScheduler(dayStartHour: s.workdayStartHour, dayEndHour: s.workdayEndHour);
});

// ---- generic offline-first collection ------------------------------------------------
abstract class CollectionNotifier<T extends Syncable> extends Notifier<List<T>> {
  String get collection;
  T decode(Map<String, dynamic> json);
  T markDeleted(T item);

  JsonStore get _store => ref.read(jsonStoreProvider);

  @override
  List<T> build() => _store.readAll(collection).map(decode).where((e) => !e.deleted).toList();

  T? byId(String id) {
    for (final e in state) {
      if (e.id == id) return e;
    }
    return null;
  }

  void upsert(T item) => upsertAll([item]);

  void upsertAll(Iterable<T> items) {
    final byId = {for (final e in state) e.id: e};
    final ids = <String>[];
    for (final item in items) {
      ids.add(item.id);
      _store.put(collection, item.id, item.toJson());
      if (item.deleted) {
        byId.remove(item.id);
      } else {
        byId[item.id] = item;
      }
    }
    state = byId.values.toList();
    // Queue for upload; sync shortly after the user stops editing.
    ref.read(syncLedgerProvider).markDirty(collection, ids);
    ref.read(syncProvider.notifier).scheduleSoon();
  }

  /// Soft delete (tombstone) so the deletion syncs to other devices.
  void remove(T item) => upsert(markDeleted(item));

  /// Re-reads from storage after a sync merge.
  void reload() => state = build();

  /// All records including tombstones, for sync.
  List<Map<String, dynamic>> rawRecords() => _store.readAll(collection);
}

// ---- events --------------------------------------------------------------------------
class EventsNotifier extends CollectionNotifier<CalendarEvent> {
  @override
  String get collection => 'events';
  @override
  CalendarEvent decode(Map<String, dynamic> json) => CalendarEvent.fromJson(json);
  @override
  CalendarEvent markDeleted(CalendarEvent item) => item.copyWith(deleted: true);

  /// Edits one occurrence of a series only: the occurrence becomes an
  /// exception of the series and a standalone override event is created.
  void updateOccurrence(EventOccurrence occ, CalendarEvent edited, {required bool thisOnly}) {
    final source = occ.event;
    if (!source.isRecurring) {
      upsert(edited.copyWith(id: source.id));
      return;
    }
    if (thisOnly) {
      final series = source.copyWith(exceptions: [...source.exceptions, occ.start]);
      final override = CalendarEvent(
        id: newId(),
        title: edited.title,
        notes: edited.notes,
        start: edited.start,
        end: edited.end,
        allDay: edited.allDay,
        category: edited.category,
        kind: edited.kind,
        seriesId: source.id,
        originalStart: occ.start,
        reminderMinutes: edited.reminderMinutes,
        alarmSound: edited.alarmSound,
        persistentAlarm: edited.persistentAlarm,
        location: edited.location,
        travelMode: edited.travelMode,
        calendarId: edited.calendarId,
      );
      upsertAll([series, override]);
    } else {
      // Shift the whole series by the same delta the user applied.
      final delta = edited.start.difference(occ.start);
      upsert(edited.copyWith(
        id: source.id,
        start: source.start.add(delta),
        end: source.start.add(delta).add(edited.duration),
        recurrence: edited.recurrence ?? source.recurrence,
        exceptions: source.exceptions,
      ));
    }
  }

  void moveOccurrence(EventOccurrence occ, DateTime newStart, {bool thisOnly = true}) {
    final d = occ.end.difference(occ.start);
    updateOccurrence(occ, occ.event.copyWith(start: newStart, end: newStart.add(d)), thisOnly: thisOnly);
  }

  void deleteOccurrence(EventOccurrence occ, {required bool thisOnly}) {
    final e = occ.event;
    if (e.isRecurring && thisOnly) {
      upsert(e.copyWith(exceptions: [...e.exceptions, occ.start]));
    } else {
      final overrides = state.where((o) => o.seriesId == e.id).map(markDeleted);
      upsertAll([markDeleted(e), ...overrides]);
    }
  }
}

final eventsProvider = NotifierProvider<EventsNotifier, List<CalendarEvent>>(EventsNotifier.new);

/// Occurrences within `[from, to)`.
final occurrencesProvider = Provider.family<List<EventOccurrence>, (DateTime, DateTime)>((ref, range) {
  final events = ref.watch(eventsProvider);
  return ref.watch(expanderProvider).expand(events, range.$1, range.$2);
});

/// Occurrences on one calendar day.
final dayOccurrencesProvider = Provider.family<List<EventOccurrence>, DateTime>((ref, day) {
  final d = DateTime(day.year, day.month, day.day);
  return ref.watch(occurrencesProvider((d, DateTime(d.year, d.month, d.day + 1))));
});

// ---- tasks / goals / habits / calendars ----------------------------------------------
class TasksNotifier extends CollectionNotifier<TaskItem> {
  @override
  String get collection => 'tasks';
  @override
  TaskItem decode(Map<String, dynamic> json) => TaskItem.fromJson(json);
  @override
  TaskItem markDeleted(TaskItem item) => item.copyWith(deleted: true);

  void toggleDone(TaskItem t) =>
      upsert(t.copyWith(done: !t.done, completedAt: t.done ? null : ref.read(clockProvider)()));
}

final tasksProvider = NotifierProvider<TasksNotifier, List<TaskItem>>(TasksNotifier.new);

class GoalsNotifier extends CollectionNotifier<Goal> {
  @override
  String get collection => 'goals';
  @override
  Goal decode(Map<String, dynamic> json) => Goal.fromJson(json);
  @override
  Goal markDeleted(Goal item) => item.copyWith(deleted: true);
}

final goalsProvider = NotifierProvider<GoalsNotifier, List<Goal>>(GoalsNotifier.new);

class HabitsNotifier extends CollectionNotifier<Habit> {
  @override
  String get collection => 'habits';
  @override
  Habit decode(Map<String, dynamic> json) => Habit.fromJson(json);
  @override
  Habit markDeleted(Habit item) => item.copyWith(deleted: true);
}

final habitsProvider = NotifierProvider<HabitsNotifier, List<Habit>>(HabitsNotifier.new);

class CalendarsNotifier extends CollectionNotifier<SharedCalendar> {
  @override
  String get collection => 'calendars';
  @override
  SharedCalendar decode(Map<String, dynamic> json) => SharedCalendar.fromJson(json);
  @override
  SharedCalendar markDeleted(SharedCalendar item) => item.copyWith(deleted: true);
}

final calendarsProvider = NotifierProvider<CalendarsNotifier, List<SharedCalendar>>(CalendarsNotifier.new);

class JournalNotifier extends CollectionNotifier<DayJournal> {
  @override
  String get collection => 'journal';
  @override
  DayJournal decode(Map<String, dynamic> json) => DayJournal.fromJson(json);
  @override
  DayJournal markDeleted(DayJournal item) => item.copyWith(deleted: true);

  DayJournal forDay(DateTime day) => byId(Habit.dayKey(day)) ?? DayJournal.empty(Habit.dayKey(day));

  void edit(DateTime day, DayJournal Function(DayJournal j) change) =>
      upsert(change(forDay(day)).copyWith(updatedAt: ref.read(clockProvider)()));
}

final journalProvider = NotifierProvider<JournalNotifier, List<DayJournal>>(JournalNotifier.new);

/// The planner page for one day (empty page if nothing written yet).
final dayJournalProvider = Provider.family<DayJournal, DateTime>((ref, day) {
  final key = Habit.dayKey(day);
  return ref.watch(journalProvider).where((j) => j.id == key).firstOrNull ?? DayJournal.empty(key);
});

/// Everything that counts towards a day: priorities, tasks due/scheduled that
/// day and habits (partial credit, e.g. 4 of 8 glasses = half a habit).
class DayProgress {
  const DayProgress({required this.done, required this.total});
  final double done;
  final int total;
  double get fraction => total == 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get percent => (fraction * 100).round();
}

final dayProgressProvider = Provider.family<DayProgress, DateTime>((ref, day) {
  final d = DateTime(day.year, day.month, day.day);
  bool sameDay(DateTime? x) => x != null && x.year == d.year && x.month == d.month && x.day == d.day;
  final priorities = ref.watch(dayJournalProvider(d)).activePriorities;
  final tasks = ref.watch(tasksProvider).where((t) => sameDay(t.due) || sameDay(t.scheduledStart) || sameDay(t.completedAt));
  final habits = ref.watch(habitsProvider);
  var done = 0.0;
  var total = 0;
  for (final p in priorities) {
    total++;
    if (p.done) done++;
  }
  for (final t in tasks) {
    total++;
    if (t.done) done++;
  }
  for (final h in habits) {
    total++;
    done += h.progressOn(d);
  }
  return DayProgress(done: done, total: total);
});

/// Goal progress including linked tasks.
final goalProgressProvider = Provider.family<double, String>((ref, goalId) {
  final goal = ref.watch(goalsProvider).where((g) => g.id == goalId).firstOrNull;
  if (goal == null) return 0;
  final linked = ref.watch(tasksProvider).where((t) => t.goalId == goalId).toList();
  return goal.progress(linkedTasks: linked.length, linkedTasksDone: linked.where((t) => t.done).length);
});

// ---- UI state ------------------------------------------------------------------------------
enum CalendarViewType { day, week, timetable, month, agenda, year }

class _ValueNotifier<T> extends Notifier<T> {
  _ValueNotifier(this._initial);
  final T _initial;
  @override
  T build() => _initial;
  void set(T value) => state = value;
}

final selectedDateProvider = NotifierProvider<_ValueNotifier<DateTime>, DateTime>(() {
  final n = DateTime.now();
  return _ValueNotifier(DateTime(n.year, n.month, n.day));
});

final calendarViewProvider =
    NotifierProvider<_ValueNotifier<CalendarViewType>, CalendarViewType>(() => _ValueNotifier(CalendarViewType.day));

final navIndexProvider = NotifierProvider<_ValueNotifier<int>, int>(() => _ValueNotifier(0));

// ---- sync --------------------------------------------------------------------------------
enum SyncProblem { none, offline, signedOut }

class SyncState {
  const SyncState({this.lastSynced, this.syncing = false, this.lastRemoteChanges = 0, this.problem = SyncProblem.none});
  final DateTime? lastSynced;
  final bool syncing;
  final int lastRemoteChanges;
  final SyncProblem problem;
}

class SyncController extends Notifier<SyncState> {
  Timer? _soon;
  bool _again = false;

  @override
  SyncState build() {
    ref.onDispose(() => _soon?.cancel());
    final last = ref.read(jsonStoreProvider).readDoc('sync_status')?['lastSynced'] as String?;
    return SyncState(lastSynced: last == null ? null : DateTime.tryParse(last));
  }

  /// Debounced sync after local edits (no-op when signed out).
  void scheduleSoon({Duration delay = const Duration(seconds: 3)}) {
    if (ref.read(syncBackendProvider) == null) return;
    _soon?.cancel();
    _soon = Timer(delay, syncNow);
  }

  Map<String, CollectionNotifier> get _notifiers => {
        'events': ref.read(eventsProvider.notifier),
        'tasks': ref.read(tasksProvider.notifier),
        'goals': ref.read(goalsProvider.notifier),
        'habits': ref.read(habitsProvider.notifier),
        'calendars': ref.read(calendarsProvider.notifier),
        'journal': ref.read(journalProvider.notifier),
      };

  void reloadAll() {
    for (final n in _notifiers.values) {
      n.reload();
    }
  }

  /// Pull → merge (last-write-wins) → push the outbox, for every collection.
  /// Returns how many records changed because of remote edits.
  Future<int> syncNow() async {
    final backend = ref.read(syncBackendProvider);
    if (backend == null) return 0;
    if (state.syncing) {
      _again = true; // run once more when the current pass ends
      return 0;
    }
    _soon?.cancel();
    state = SyncState(lastSynced: state.lastSynced, syncing: true);
    var changes = 0;
    var problem = SyncProblem.none;
    var lastSynced = state.lastSynced;
    try {
      final report = await SyncRunner(ref.read(jsonStoreProvider), backend, ref.read(syncLedgerProvider)).run();
      for (final c in report.changedCollections) {
        _notifiers[c]?.reload();
      }
      changes = report.remoteChanges;
      lastSynced = ref.read(clockProvider)();
      await ref.read(jsonStoreProvider).writeDoc('sync_status', {'lastSynced': lastSynced.toIso8601String()});
    } on SyncAuthException {
      problem = SyncProblem.signedOut;
      await ref.read(accountProvider.notifier).set(null);
    } on SyncNetworkException {
      problem = SyncProblem.offline;
    }
    if (!ref.mounted) return changes;
    state = SyncState(lastSynced: lastSynced, lastRemoteChanges: changes, problem: problem);
    if (_again) {
      _again = false;
      scheduleSoon(delay: const Duration(milliseconds: 300));
    }
    return changes;
  }
}

final syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
