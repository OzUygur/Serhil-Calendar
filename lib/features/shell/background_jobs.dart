import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/providers.dart';
import '../../services/notification_service.dart';
import '../../services/prayer_service.dart';

/// Keeps notifications, alarms and the Home Screen widget in step with data.
/// Wraps the shell so it runs once per app session.
class BackgroundJobs extends ConsumerStatefulWidget {
  const BackgroundJobs({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<BackgroundJobs> createState() => _BackgroundJobsState();
}

class _BackgroundJobsState extends ConsumerState<BackgroundJobs> with WidgetsBindingObserver {
  Timer? _debounce;
  Timer? _poll;
  bool _initialised = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Cloud sync: on start, on resume and every 2 minutes while open
    // (cheap when nothing changed — one small request per collection).
    _poll = Timer.periodic(const Duration(minutes: 2), (_) => _syncIfSignedIn());
    Future.microtask(_syncIfSignedIn);
  }

  void _syncIfSignedIn() {
    if (!mounted || ref.read(accountProvider) == null) return;
    ref.read(syncProvider.notifier).syncNow();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncIfSignedIn();
    if (state == AppLifecycleState.paused) _syncIfSignedIn(); // flush the outbox
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final l = context.l10n;
    final notifications = ref.read(notificationServiceProvider);
    notifications.init(labels: AlertLabels(snooze: l.snooze, dismiss: l.dismiss)).then((_) => _schedule());
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      _rescheduleAlerts();
      _updateHomeWidget();
    });
  }

  Future<void> _rescheduleAlerts() async {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.read(clockProvider)();
    final settings = ref.read(settingsProvider);
    final occurrences = ref.read(occurrencesProvider((now, now.add(const Duration(days: 7)))));
    final alerts = <PlannedAlert>[];

    for (final o in occurrences) {
      final e = o.event;
      for (final m in e.reminderMinutes) {
        alerts.add(PlannedAlert(
          key: '${o.key}#$m',
          at: o.start.subtract(Duration(minutes: m)),
          title: e.title,
          body: e.allDay ? l.allDay : dt.timeRange(o.start, o.end),
          type: e.persistentAlarm ? AlertType.alarm : AlertType.reminder,
          sound: e.alarmSound,
        ));
      }
      // "Time to leave" using the offline commute estimate.
      if (e.location?.hasCoordinates == true && !e.allDay) {
        final plan = await ref.read(commuteServiceProvider).plan(
              event: e,
              start: o.start,
              fromLat: settings.homeLatitude,
              fromLng: settings.homeLongitude,
            );
        if (plan != null) {
          alerts.add(PlannedAlert(
            key: '${o.key}#leave',
            at: plan.leaveAt,
            title: l.timeToLeave,
            body: l.timeToLeaveBody(e.title, plan.travel.inMinutes),
            type: AlertType.leave,
          ));
        }
      }
    }

    for (final t in ref.read(tasksProvider)) {
      if (t.done || t.due == null) continue;
      alerts.add(PlannedAlert(
        key: 'task-${t.id}',
        at: t.due!.subtract(const Duration(hours: 1)),
        title: t.title,
        body: l.dueOn(dt.time(t.due!)),
      ));
    }

    if (settings.adhanReminders) {
      final prayer = ref.read(prayerServiceProvider);
      for (var d = 0; d < 2; d++) {
        for (final p in prayer.timesFor(
          date: now.add(Duration(days: d)),
          latitude: settings.homeLatitude,
          longitude: settings.homeLongitude,
          method: settings.prayerMethod,
          hanafi: settings.hanafi,
        )) {
          if (p.name == PrayerName.sunrise) continue;
          alerts.add(PlannedAlert(
            key: 'prayer-${p.time.toIso8601String()}',
            at: p.time,
            title: l.prayerLabel(p.name),
            body: dt.time(p.time),
            type: AlertType.adhan,
            sound: AlarmSound.adhan,
          ));
        }
      }
    }
    await ref.read(notificationServiceProvider).replaceAll(alerts);
  }

  void _updateHomeWidget() {
    if (kIsWeb) return;
    final dt = DateText.of(context);
    final now = ref.read(clockProvider)();
    final today = ref.read(dayOccurrencesProvider(now));
    final next = today.where((o) => o.end.isAfter(now)).firstOrNull;
    final tasks = ref.read(tasksProvider).where((t) => t.due != null && t.due!.day == now.day).toList();
    final habits = ref.read(habitsProvider);
    ref.read(homeWidgetServiceProvider).update(
          dateLabel: dt.weekdayDayMonth(now),
          nextTitle: next?.event.title ?? context.l10n.noEvents,
          nextTime: next == null ? '' : dt.time(next.start),
          tasksDone: tasks.where((t) => t.done).length,
          tasksTotal: tasks.length,
          habitsDone: habits.where((h) => h.doneOn(now)).length,
          habitsTotal: habits.length,
          rtl: context.isRtl,
        );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(eventsProvider, (_, _) => _schedule());
    ref.listen(tasksProvider, (_, _) => _schedule());
    ref.listen(habitsProvider, (_, _) => _schedule());
    ref.listen(settingsProvider, (_, _) => _schedule());
    // Instant alerts for changes arriving from shared calendars.
    ref.listen(syncProvider, (prev, next) {
      if (prev?.problem != SyncProblem.signedOut && next.problem == SyncProblem.signedOut) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(context.l10n.sessionExpired)));
      }
      if (prev?.syncing == true && !next.syncing && next.lastRemoteChanges > 0) {
        Haptics.success();
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(context.l10n.syncUpdates(next.lastRemoteChanges))));
        ref.read(notificationServiceProvider).showNow(PlannedAlert(
              key: 'sync-${next.lastSynced}',
              at: DateTime.now(),
              title: context.l10n.sharedCalendars,
              body: context.l10n.syncUpdates(next.lastRemoteChanges),
              type: AlertType.sync,
            ));
      }
    });
    return widget.child;
  }
}
