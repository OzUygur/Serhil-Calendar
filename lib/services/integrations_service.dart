
import 'package:device_calendar/device_calendar.dart' as dc;
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:geolocator/geolocator.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../data/models/calendar_event.dart';
import '../data/models/recurrence.dart';

const _uuid = Uuid();

/// Two-way sync with the phone's native calendars (Google / iCloud / Exchange
/// accounts configured on the device) through `device_calendar`.
class DeviceCalendarSync {
  DeviceCalendarSync({dc.DeviceCalendarPlugin? plugin}) : _plugin = plugin ?? dc.DeviceCalendarPlugin();
  final dc.DeviceCalendarPlugin _plugin;
  static const exportCalendarName = 'Kalindar';

  Future<bool> ensurePermission() async {
    final has = await _plugin.hasPermissions();
    if (has.data == true) return true;
    final req = await _plugin.requestPermissions();
    return req.data == true;
  }

  Future<List<dc.Calendar>> calendars() async => (await _plugin.retrieveCalendars()).data?.toList() ?? [];

  /// Imports device events in `[from, to)` that are not ours yet.
  /// Returns new [CalendarEvent]s with `externalId` set.
  Future<List<CalendarEvent>> importEvents(DateTime from, DateTime to, Set<String> knownExternalIds) async {
    if (!await ensurePermission()) return [];
    final out = <CalendarEvent>[];
    for (final cal in await calendars()) {
      if (cal.name == exportCalendarName) continue;
      final res = await _plugin.retrieveEvents(cal.id, dc.RetrieveEventsParams(startDate: from, endDate: to));
      for (final e in res.data ?? <dc.Event>[]) {
        if (e.eventId == null || e.start == null || e.end == null) continue;
        if (knownExternalIds.contains(e.eventId)) continue;
        out.add(CalendarEvent(
          id: _uuid.v4(),
          title: e.title ?? '',
          notes: e.description ?? '',
          start: e.start!.toLocal(),
          end: e.end!.toLocal(),
          allDay: e.allDay ?? false,
          externalId: e.eventId,
        ));
      }
    }
    return out;
  }

  Future<String?> _exportCalendarId() async {
    final existing = (await calendars()).where((c) => c.name == exportCalendarName && c.isReadOnly != true);
    if (existing.isNotEmpty) return existing.first.id;
    final created = await _plugin.createCalendar(exportCalendarName);
    return created.data;
  }

  /// Writes app events into the device "Kalindar" calendar. Returns a map of
  /// our event id → device event id so callers can store `externalId`.
  Future<Map<String, String>> exportEvents(Iterable<CalendarEvent> events) async {
    if (!await ensurePermission()) return {};
    final calId = await _exportCalendarId();
    if (calId == null) return {};
    final ids = <String, String>{};
    for (final e in events.where((e) => !e.deleted && e.seriesId == null)) {
      final ev = dc.Event(
        calId,
        eventId: e.externalId,
        title: e.title,
        description: e.notes,
        start: tz.TZDateTime.from(e.start, tz.local),
        end: tz.TZDateTime.from(e.end, tz.local),
        allDay: e.allDay,
        reminders: e.reminderMinutes.map((m) => dc.Reminder(minutes: m)).toList(),
        recurrenceRule: _toDeviceRule(e.recurrence),
      );
      final res = await _plugin.createOrUpdateEvent(ev);
      final newId = res?.data;
      if (newId != null) ids[e.id] = newId;
    }
    return ids;
  }

  static dc.RecurrenceRule? _toDeviceRule(RecurrenceRule? r) {
    if (r == null) return null;
    return dc.RecurrenceRule(
      switch (r.frequency) {
        RecurrenceFrequency.daily => dc.RecurrenceFrequency.Daily,
        RecurrenceFrequency.weekly => dc.RecurrenceFrequency.Weekly,
        RecurrenceFrequency.monthly => dc.RecurrenceFrequency.Monthly,
        RecurrenceFrequency.yearly => dc.RecurrenceFrequency.Yearly,
      },
      interval: r.interval,
      totalOccurrences: r.count,
      endDate: r.count == null ? r.until : null,
      daysOfWeek: r.weekdays.map((d) => dc.DayOfWeek.values[d - 1]).toList(),
    );
  }
}

/// Imports birthdays from the address book as yearly all-day events.
class ContactsBirthdayImporter {
  Future<List<CalendarEvent>> importBirthdays({required int year, required String Function(String name) titleFor}) async {
    final status = await fc.FlutterContacts.permissions.request(fc.PermissionType.read);
    if (status != fc.PermissionStatus.granted && status != fc.PermissionStatus.limited) return [];
    final contacts = await fc.FlutterContacts.getAll(properties: {fc.ContactProperty.name, fc.ContactProperty.event});
    final out = <CalendarEvent>[];
    for (final c in contacts) {
      for (final ev in c.events) {
        if (ev.label.label != fc.EventLabel.birthday) continue;
        final start = DateTime(year, ev.month, ev.day);
        out.add(CalendarEvent(
          id: 'bday-${c.id}',
          title: titleFor(c.displayName ?? ''),
          start: start,
          end: start.add(const Duration(days: 1)),
          allDay: true,
          kind: ReminderKind.birthday,
          category: EventCategory.family,
          recurrence: RecurrenceRule.yearly,
          reminderMinutes: const [24 * 60],
        ));
      }
    }
    return out;
  }
}

/// Email integration: opens the mail app with a pre-filled agenda/invite.
class EmailComposer {
  Future<bool> compose({required String subject, required String body, List<String> to = const []}) {
    final uri = Uri(
      scheme: 'mailto',
      path: to.join(','),
      query: 'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
    );
    return launchUrl(uri);
  }
}

/// Device location for prayer times, weather and commute.
class LocationService {
  Future<Position?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Pushes a compact "today" snapshot to the native Home Screen widgets
/// (Android `KalindarWidgetProvider`, iOS `KalindarWidget` WidgetKit extension).
class HomeWidgetService {
  static const appGroupId = 'group.com.kalindar.kalindar';
  static const androidProvider = 'KalindarWidgetProvider';
  static const iOSKind = 'KalindarWidget';

  Future<void> update({
    required String dateLabel,
    required String nextTitle,
    required String nextTime,
    required int tasksDone,
    required int tasksTotal,
    required int habitsDone,
    required int habitsTotal,
    required bool rtl,
  }) async {
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      await HomeWidget.saveWidgetData<String>('date_label', dateLabel);
      await HomeWidget.saveWidgetData<String>('next_title', nextTitle);
      await HomeWidget.saveWidgetData<String>('next_time', nextTime);
      final total = tasksTotal + habitsTotal;
      final percent = total == 0 ? 0 : ((tasksDone + habitsDone) * 100 / total).round();
      await HomeWidget.saveWidgetData<int>('progress', percent);
      await HomeWidget.saveWidgetData<String>('tasks_label', '✓ $tasksDone/$tasksTotal');
      await HomeWidget.saveWidgetData<String>('habits_label', '◎ $habitsDone/$habitsTotal');
      await HomeWidget.saveWidgetData<bool>('rtl', rtl);
      await HomeWidget.updateWidget(androidName: androidProvider, iOSName: iOSKind);
    } catch (_) {
      // Widgets are optional (e.g. not installed, or running in tests).
    }
  }
}
