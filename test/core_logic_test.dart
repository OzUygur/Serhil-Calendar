import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/data/models/app_settings.dart';
import 'package:kalindar/data/models/calendar_event.dart';
import 'package:kalindar/data/models/habit.dart';
import 'package:kalindar/data/models/recurrence.dart';
import 'package:kalindar/data/models/task_item.dart';
import 'package:kalindar/data/sync/sync_engine.dart';
import 'package:kalindar/services/auto_scheduler.dart';
import 'package:kalindar/services/hijri_service.dart';
import 'package:kalindar/services/ics_exporter.dart';
import 'package:kalindar/services/prayer_service.dart';
import 'package:kalindar/services/recurrence_expander.dart';
import 'package:kalindar/services/weather_commute_service.dart';

CalendarEvent ev(String id, DateTime start, int minutes, {RecurrenceRule? rule, List<DateTime> ex = const []}) =>
    CalendarEvent(id: id, title: id, start: start, end: start.add(Duration(minutes: minutes)), recurrence: rule, exceptions: ex);

void main() {
  const expander = RecurrenceExpander();

  group('Recurrence', () {
    test('weekly Mon+Wed class, with a single-instance exception', () {
      final series = ev('math', DateTime(2027, 1, 4, 8), 45, // Monday
          rule: const RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [1, 3]),
          ex: [DateTime(2027, 1, 6, 8)]);
      final occ = expander.expand([series], DateTime(2027, 1, 1), DateTime(2027, 1, 15));
      expect(occ.map((o) => o.start.day), [4, 11, 13]);
    });

    test('monthly on the 31st skips short months', () {
      final s = ev('rent', DateTime(2027, 1, 31, 9), 15, rule: RecurrenceRule.monthly);
      final occ = expander.expand([s], DateTime(2027, 1, 1), DateTime(2027, 6, 1));
      expect(occ.map((o) => o.start.month), [1, 3, 5]);
    });

    test('yearly birthday on Feb 29 only in leap years', () {
      final s = ev('bday', DateTime(2024, 2, 29), 60, rule: RecurrenceRule.yearly);
      final occ = expander.expand([s], DateTime(2024, 1, 1), DateTime(2033, 1, 1));
      expect(occ.map((o) => o.start.year), [2024, 2028, 2032]);
    });

    test('count and until limits', () {
      final counted = ev('c', DateTime(2027, 1, 1, 9), 30, rule: const RecurrenceRule(frequency: RecurrenceFrequency.daily, count: 3));
      expect(expander.expand([counted], DateTime(2027, 1, 1), DateTime(2027, 2, 1)).length, 3);
      final until = ev('u', DateTime(2027, 1, 1, 9), 30,
          rule: RecurrenceRule(frequency: RecurrenceFrequency.daily, interval: 2, until: DateTime(2027, 1, 7)));
      expect(expander.expand([until], DateTime(2027, 1, 1), DateTime(2027, 2, 1)).map((o) => o.start.day), [1, 3, 5, 7]);
    });

    test('RRULE export', () {
      expect(const RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [3, 1]).toRRule(), 'FREQ=WEEKLY;INTERVAL=1;BYDAY=MO,WE');
    });
  });

  group('Conflicts', () {
    test('detects overlaps but not back-to-back events', () {
      final day = DateTime(2027, 3, 1);
      final occ = expander.expand([
        ev('a', DateTime(2027, 3, 1, 14), 60),
        ev('b', DateTime(2027, 3, 1, 14, 30), 60),
        ev('c', DateTime(2027, 3, 1, 15, 30), 30),
      ], day, day.add(const Duration(days: 1)));
      const d = ConflictDetector();
      expect(d.conflictsWith(DateTime(2027, 3, 1, 15), DateTime(2027, 3, 1, 15, 30), occ).map((o) => o.event.id), ['b']);
      expect(d.conflictGroups(occ).single.map((o) => o.event.id), ['a', 'b']); // c starts when b ends
    });
  });

  group('AutoScheduler', () {
    const scheduler = AutoScheduler(dayStartHour: 9, dayEndHour: 17, bufferMinutes: 10, horizonDays: 2);
    final now = DateTime(2027, 3, 1, 8); // Monday 08:00

    test('free blocks respect busy time and buffers', () {
      final busy = expander.expand([ev('m', DateTime(2027, 3, 1, 10), 60)], now, now.add(const Duration(days: 2)));
      final blocks = scheduler.freeBlocks(now, busy);
      expect(blocks.first.start, DateTime(2027, 3, 1, 9));
      expect(blocks.first.end, DateTime(2027, 3, 1, 9, 50));
      expect(blocks[1].start, DateTime(2027, 3, 1, 11, 10));
    });

    test('urgent task with a near deadline goes first; impossible tasks are reported', () {
      final busy = <EventOccurrence>[];
      final tasks = [
        TaskItem(id: 'later', title: 'later', estimateMinutes: 60, due: DateTime(2027, 3, 2, 17)),
        TaskItem(id: 'urgent', title: 'urgent', estimateMinutes: 60, urgent: true, important: true, due: DateTime(2027, 3, 1, 12)),
        TaskItem(id: 'huge', title: 'huge', estimateMinutes: 600, due: DateTime(2027, 3, 1, 12)),
        TaskItem(id: 'done', title: 'done', done: true),
      ];
      final plan = scheduler.plan(now: now, tasks: tasks, busy: busy);
      expect(plan.placed.first.task.id, 'urgent');
      expect(plan.placed.first.start, DateTime(2027, 3, 1, 9));
      expect(plan.placed.any((p) => p.task.id == 'later'), isTrue);
      expect(plan.unplaced.map((t) => t.id), ['huge']);
      // Nothing overlaps.
      for (var i = 1; i < plan.placed.length; i++) {
        expect(plan.placed[i].start.isBefore(plan.placed[i - 1].end), isFalse);
      }
    });
  });

  group('Sync merge (last-write-wins)', () {
    test('newer remote replaces local; newer local is pushed; tombstones propagate', () {
      final local = [
        {'id': '1', 'title': 'old', 'updatedAt': '2027-01-01T10:00:00.000'},
        {'id': '2', 'title': 'mine', 'updatedAt': '2027-01-02T10:00:00.000'},
        {'id': '3', 'title': 'local only', 'updatedAt': '2027-01-01T10:00:00.000'},
      ];
      final remote = [
        {'id': '1', 'title': 'new', 'updatedAt': '2027-01-03T10:00:00.000'},
        {'id': '2', 'title': 'theirs', 'updatedAt': '2027-01-01T09:00:00.000'},
        {'id': '4', 'title': 'gone', 'deleted': true, 'updatedAt': '2027-01-03T10:00:00.000'},
      ];
      final r = mergeRecords(local, remote);
      expect(r.merged['1']!['title'], 'new');
      expect(r.merged['2']!['title'], 'mine');
      expect(r.merged['4']!['deleted'], isTrue);
      expect(r.changedLocally, {'1', '4'});
      expect(r.toPush.map((e) => e['id']), ['2', '3']);
    });

    test('two devices converge through the in-memory backend', () async {
      final backend = InMemorySyncBackend();
      await backend.push('events', [
        {'id': 'x', 'title': 'A', 'updatedAt': '2027-01-01T10:00:00.000'},
      ]);
      await backend.push('events', [
        {'id': 'x', 'title': 'stale', 'updatedAt': '2026-12-01T10:00:00.000'},
      ]);
      final pulled = await backend.pull('events', null);
      expect(pulled.records.single['title'], 'A');
    });
  });

  group('Habits', () {
    test('streak survives an unfinished today', () {
      final today = DateTime(2027, 5, 10);
      var h = Habit(id: 'h', name: 'water', target: 2);
      for (final d in [7, 8, 9]) {
        h = h.checkIn(DateTime(2027, 5, d), delta: 2);
      }
      expect(h.streak(today), 3);
      h = h.checkIn(today);
      expect(h.progressOn(today), 0.5);
      expect(h.streak(today), 3);
      h = h.checkIn(today);
      expect(h.streak(today), 4);
    });
  });

  group('Hijri, holidays & prayer times', () {
    const hijri = HijriService();
    test('known conversion: 1 Ramadan 1448 ≈ early Feb 2027', () {
      final g = hijri.toGregorian(1448, 9, 1);
      expect(g.year, 2027);
      expect(g.month, 2);
      final back = hijri.fromGregorian(g);
      expect((back.year, back.month, back.day), (1448, 9, 1));
    });

    test('2027 has Eid al-Fitr and Eid al-Adha', () {
      final hs = const HolidayService().holidaysFor(2027, {HolidayRegion.islamic, HolidayRegion.uyghur});
      final ids = hs.map((h) => h.id).toSet();
      expect(ids, containsAll([HolidayId.eidAlFitr, HolidayId.eidAlAdha, HolidayId.nowruz]));
      expect(hs.firstWhere((h) => h.id == HolidayId.nowruz).date, DateTime(2027, 3, 21));
    });

    test('Uyghur Hijri formatting', () {
      expect(hijri.format(hijri.toGregorian(1448, 9, 1), 'ug'), '1448-يىلى رامىزان 1');
    });

    test('prayer times are ordered and in range', () {
      final times = const PrayerService().timesFor(date: DateTime(2027, 6, 1), latitude: 41.0082, longitude: 28.9784, method: PrayerMethod.turkiye);
      for (var i = 1; i < times.length; i++) {
        expect(times[i].time.isAfter(times[i - 1].time), isTrue, reason: '${times[i].name}');
      }
      final qibla = const PrayerService().qibla(43.8256, 87.6168);
      expect(qibla, inInclusiveRange(250, 290)); // Ürümqi faces roughly west
    });
  });

  group('Weather & commute', () {
    test('parses Open-Meteo hourly JSON', () {
      final list = WeatherService.parseHourly({
        'hourly': {
          'time': ['2027-03-01T08:00', '2027-03-01T09:00'],
          'temperature_2m': [3.4, 5.1],
          'weather_code': [61, 0],
          'precipitation_probability': [80, 5],
        },
      });
      expect(list.first.condition, WeatherCondition.rain);
      expect(list.first.isWet, isTrue);
      expect(list.last.condition, WeatherCondition.clear);
    });

    test('leave-by time includes rush hour and rain', () async {
      final e = CalendarEvent(
        id: 'e',
        title: 'Client',
        start: DateTime(2027, 3, 1, 9),
        end: DateTime(2027, 3, 1, 10),
        location: const EventLocation(name: 'Office', latitude: 43.88, longitude: 87.56),
      );
      final rain = HourlyWeather(time: DateTime(2027, 3, 1, 9), temperatureC: 4, condition: WeatherCondition.rain, precipitationProbability: 90);
      final dry = await const CommuteService().plan(event: e, start: e.start, fromLat: 43.8256, fromLng: 87.6168);
      final wet = await const CommuteService().plan(event: e, start: e.start, fromLat: 43.8256, fromLng: 87.6168, weather: rain);
      expect(dry!.leaveAt.isBefore(e.start), isTrue);
      expect(wet!.leaveAt.isBefore(dry.leaveAt), isTrue);
    });
  });

  test('ICS export contains RRULE, EXDATE and alarms', () {
    final s = ev('weekly', DateTime(2027, 1, 4, 8), 45, rule: RecurrenceRule.weekly, ex: [DateTime(2027, 1, 11, 8)]);
    final ics = const IcsExporter().export([s], now: DateTime.utc(2027));
    expect(ics, contains('BEGIN:VCALENDAR'));
    expect(ics, contains('RRULE:FREQ=WEEKLY;INTERVAL=1'));
    expect(ics, contains('EXDATE:'));
    expect(ics, contains('TRIGGER:-PT10M'));
    expect(ics.split('\r\n').every((line) => line.length <= 75), isTrue);
  });
}
