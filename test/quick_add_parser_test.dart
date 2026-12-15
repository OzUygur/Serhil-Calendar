import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/data/models/calendar_event.dart';
import 'package:kalindar/data/models/recurrence.dart';
import 'package:kalindar/services/quick_add_parser.dart';

void main() {
  const parser = QuickAddParser();
  // Tuesday 15 December 2026, 10:00
  final now = DateTime(2026, 12, 15, 10);

  group('English', () {
    test('doctor tomorrow at 3 PM', () {
      final r = parser.parse('I am going to the doctor tomorrow at 3 PM', now: now);
      expect(r.language, 'en');
      expect(r.title, 'Going to the doctor');
      expect(r.start, DateTime(2026, 12, 16, 15));
      expect(r.category, EventCategory.health);
    });

    test('meeting next monday 9:30 am for 2 hours', () {
      final r = parser.parse('Team meeting next Monday 9:30 am for 2 hours', now: now);
      expect(r.title, 'Team meeting');
      expect(r.start, DateTime(2026, 12, 21, 9, 30));
      expect(r.end, DateTime(2026, 12, 21, 11, 30));
      expect(r.kind, ReminderKind.meeting);
      expect(r.category, EventCategory.work);
    });

    test('recurring weekly', () {
      final r = parser.parse('Gym every monday at 7pm', now: now);
      expect(r.recurrence, const RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [1]));
      expect(r.hour, 19);
      expect(r.title, 'Gym');
    });

    test('explicit date, birthday is all-day yearly', () {
      final r = parser.parse("Mom's birthday on March 8", now: now);
      expect(r.date, DateTime(2027, 3, 8));
      expect(r.allDay, isTrue);
      expect(r.recurrence?.frequency, RecurrenceFrequency.yearly);
      expect(r.kind, ReminderKind.birthday);
    });

    test('bare numbers stay in the title', () {
      final r = parser.parse('Buy 2 notebooks tomorrow', now: now);
      expect(r.title, 'Buy 2 notebooks');
      expect(r.hasTime, isFalse);
      expect(r.date, DateTime(2026, 12, 16));
    });

    test('pay rent', () {
      final r = parser.parse('Pay rent on 1/1 at 9', now: now);
      expect(r.kind, ReminderKind.bill);
      expect(r.start, DateTime(2027, 1, 1, 9));
    });
  });

  group('Turkish', () {
    test("yarın saat 15'te doktora gideceğim", () {
      final r = parser.parse("Yarın saat 15'te doktora gideceğim", now: now);
      expect(r.language, 'tr');
      expect(r.title, 'Doktora gideceğim');
      expect(r.start, DateTime(2026, 12, 16, 15));
      expect(r.category, EventCategory.health);
    });

    test('cumartesi akşam 8 sinema → evening', () {
      final r = parser.parse('Cumartesi akşam 8de film', now: now);
      expect(r.start, DateTime(2026, 12, 19, 20));
      expect(r.category, EventCategory.rest);
    });

    test('her pazartesi toplantı', () {
      final r = parser.parse('Her pazartesi saat 10 toplantı', now: now);
      expect(r.recurrence?.weekdays, [1]);
      expect(r.hour, 10);
      expect(r.kind, ReminderKind.meeting);
    });

    test('25 aralık sınav', () {
      final r = parser.parse('25 Aralık matematik sınavı', now: now);
      expect(r.date, DateTime(2026, 12, 25));
      expect(r.kind, ReminderKind.exam);
      expect(r.category, EventCategory.study);
    });
  });

  group('Uyghur', () {
    test('ئەتە سائەت 3 تە دوختۇرغا بارىمەن', () {
      final r = parser.parse('ئەتە سائەت 3 تە دوختۇرغا بارىمەن', now: now);
      expect(r.language, 'ug');
      expect(r.title, 'دوختۇرغا بارىمەن');
      expect(r.start, DateTime(2026, 12, 16, 15));
      expect(r.category, EventCategory.health);
    });

    test('ئەتىگەن 8 دە ئىمتىھان with weekday', () {
      final r = parser.parse('جۈمە كۈنى ئەتىگەن سائەت 8 دە ماتېماتىكا ئىمتىھانى', now: now);
      expect(r.date, DateTime(2026, 12, 18));
      expect(r.hour, 8);
      expect(r.kind, ReminderKind.exam);
      expect(r.title, 'ماتېماتىكا ئىمتىھانى');
    });

    test('traditional month name', () {
      final r = parser.parse('5-قەھرىتان يىغىن', now: now);
      expect(r.date, DateTime(2027, 1, 5));
      expect(r.kind, ReminderKind.meeting);
    });

    test('ھەر كۈنى دورا ئىچىش', () {
      final r = parser.parse('ھەر كۈنى سائەت 21:00 دە دورا ئىچىش', now: now);
      expect(r.recurrence, RecurrenceRule.daily);
      expect(r.hour, 21);
      expect(r.kind, ReminderKind.medication);
      expect(r.title, 'دورا ئىچىش');
    });

    test('يەكشەنبە is not mistaken for شەنبە', () {
      final r = parser.parse('يەكشەنبە ئائىلە بىلەن ساياھەت', now: now);
      expect(r.date, DateTime(2026, 12, 20));
    });
  });
}
