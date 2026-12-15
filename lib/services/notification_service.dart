import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/calendar_event.dart';

/// What the notification is about; picks the Android channel and the
/// interruption level.
enum AlertType { reminder, alarm, leave, adhan, habit, sync }

/// One thing that should ring/notify at [at].
class PlannedAlert {
  const PlannedAlert({
    required this.key,
    required this.at,
    required this.title,
    required this.body,
    this.type = AlertType.reminder,
    this.sound = AlarmSound.systemDefault,
  });

  /// Stable key; the notification id is derived from it.
  final String key;
  final DateTime at;
  final String title;
  final String body;
  final AlertType type;
  final AlarmSound sound;

  int get id => (key.hashCode & 0x7fffffff);
}

/// Localised labels for notification action buttons.
class AlertLabels {
  const AlertLabels({required this.snooze, required this.dismiss});
  final String snooze;
  final String dismiss;
}

const _snoozeAction = 'snooze_10';
const _dismissAction = 'dismiss';
const _darwinCategory = 'kalindar_reminder';

/// Re-posts a snoozed notification 10 minutes later. Runs in a background
/// isolate when the app is terminated, so it must be top-level.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  if (response.actionId != _snoozeAction || response.payload == null) return;
  final service = NotificationService();
  await service.init(labels: const AlertLabels(snooze: 'Snooze 10 min', dismiss: 'Dismiss'));
  await service.snooze(response.payload!);
}

/// Reliable reminders and alarms via `flutter_local_notifications`:
/// exact scheduling, custom sounds, persistent (insistent full-screen) alarms
/// and a snooze action.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exact = false;
  AlertLabels _labels = const AlertLabels(snooze: 'Snooze 10 min', dismiss: 'Dismiss');

  /// iOS allows at most 64 pending local notifications per app.
  static const maxPending = 60;

  Future<void> init({required AlertLabels labels}) async {
    _labels = labels;
    if (_ready || kIsWeb) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    final darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
      notificationCategories: [
        DarwinNotificationCategory(_darwinCategory, actions: [
          DarwinNotificationAction.plain(_snoozeAction, labels.snooze),
          DarwinNotificationAction.plain(_dismissAction, labels.dismiss,
              options: {DarwinNotificationActionOption.destructive}),
        ]),
      ],
    );
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
      ),
      onDidReceiveNotificationResponse: (r) async {
        if (r.actionId == _snoozeAction && r.payload != null) await snooze(r.payload!);
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _ready = true;
  }

  /// Asks for notification + exact alarm permissions.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    var granted = true;
    if (android != null) {
      granted = await android.requestNotificationsPermission() ?? false;
      _exact = await android.canScheduleExactNotifications() ?? false;
      if (!_exact) {
        await android.requestExactAlarmsPermission();
        _exact = await android.canScheduleExactNotifications() ?? false;
      }
    }
    if (ios != null) {
      granted = await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    }
    return granted;
  }

  static String _soundFile(AlarmSound s) => switch (s) {
        AlarmSound.chime => 'chime',
        AlarmSound.bell => 'bell',
        AlarmSound.alarm => 'alarm',
        AlarmSound.adhan => 'adhan',
        AlarmSound.systemDefault => '',
      };

  NotificationDetails _details(PlannedAlert a) {
    final file = _soundFile(a.sound);
    final persistent = a.type == AlertType.alarm;
    final channelId = '${a.type.name}_${a.sound.name}';
    final android = AndroidNotificationDetails(
      channelId,
      switch (a.type) {
        AlertType.reminder => 'Reminders',
        AlertType.alarm => 'Alarms',
        AlertType.leave => 'Time to leave',
        AlertType.adhan => 'Adhan',
        AlertType.habit => 'Habits',
        AlertType.sync => 'Shared calendar updates',
      },
      channelDescription: 'Kalindar ${a.type.name} (${a.sound.name})',
      importance: persistent ? Importance.max : Importance.high,
      priority: persistent ? Priority.max : Priority.high,
      sound: file.isEmpty ? null : RawResourceAndroidNotificationSound(file),
      category: persistent ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
      fullScreenIntent: persistent,
      ongoing: persistent,
      autoCancel: !persistent,
      // FLAG_INSISTENT: repeat the sound until the user reacts.
      additionalFlags: persistent ? Int32List.fromList([4]) : null,
      audioAttributesUsage: persistent || a.type == AlertType.adhan
          ? AudioAttributesUsage.alarm
          : AudioAttributesUsage.notification,
      actions: [
        AndroidNotificationAction(_snoozeAction, _labels.snooze),
        AndroidNotificationAction(_dismissAction, _labels.dismiss, cancelNotification: true),
      ],
    );
    final ios = DarwinNotificationDetails(
      sound: file.isEmpty ? null : '$file.wav',
      categoryIdentifier: _darwinCategory,
      interruptionLevel: persistent || a.type == AlertType.leave
          ? InterruptionLevel.timeSensitive
          : InterruptionLevel.active,
    );
    return NotificationDetails(android: android, iOS: ios);
  }

  String _payload(PlannedAlert a) => jsonEncode({
        'key': a.key,
        'title': a.title,
        'body': a.body,
        'type': a.type.name,
        'sound': a.sound.name,
      });

  Future<void> snooze(String payload, {Duration by = const Duration(minutes: 10)}) async {
    final j = jsonDecode(payload) as Map<String, dynamic>;
    await schedule(PlannedAlert(
      key: '${j['key']}#snooze',
      at: DateTime.now().add(by),
      title: j['title'] as String,
      body: j['body'] as String,
      type: AlertType.values.byName(j['type'] as String),
      sound: AlarmSound.values.byName(j['sound'] as String),
    ));
  }

  Future<void> schedule(PlannedAlert a) async {
    if (!_ready || a.at.isBefore(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: a.id,
      scheduledDate: tz.TZDateTime.from(a.at, tz.local),
      notificationDetails: _details(a),
      androidScheduleMode: a.type == AlertType.alarm && _exact
          ? AndroidScheduleMode.alarmClock
          : (_exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle),
      title: a.title,
      body: a.body,
      payload: _payload(a),
    );
  }

  Future<void> showNow(PlannedAlert a) async {
    if (!_ready) return;
    await _plugin.show(id: a.id, title: a.title, body: a.body, notificationDetails: _details(a), payload: _payload(a));
  }

  /// Replaces every pending notification with [alerts] (soonest first,
  /// capped at [maxPending]).
  Future<void> replaceAll(List<PlannedAlert> alerts) async {
    if (!_ready) return;
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    final upcoming = alerts.where((a) => a.at.isAfter(now)).toList()..sort((a, b) => a.at.compareTo(b.at));
    for (final a in upcoming.take(maxPending)) {
      await schedule(a);
    }
  }
}
