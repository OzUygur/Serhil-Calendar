import 'package:hijri/hijri_calendar.dart';

/// A Hijri (ھىجرىيە) date.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;
}

/// Gregorian ⇄ Islamic Hijri conversion (Umm al-Qura tables via `hijri`)
/// with an optional ±day adjustment for local moon sighting.
class HijriService {
  const HijriService({this.adjustDays = 0});
  final int adjustDays;

  static const monthNames = <String, List<String>>{
    'ug': ['مۇھەررەم', 'سەپەر', 'رەبىئۇلئەۋۋەل', 'رەبىئۇلئاخىر', 'جامادىيەلئەۋۋەل', 'جامادىيەلئاخىر', 'رەجەب', 'شەئبان', 'رامىزان', 'شەۋۋال', 'زۇلقەئدە', 'زۇلھەججە'],
    'tr': ['Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir', 'Cemaziyelevvel', 'Cemaziyelahir', 'Recep', 'Şaban', 'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce'],
    'en': ['Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhu al-Qadah', 'Dhu al-Hijjah'],
  };

  HijriDate fromGregorian(DateTime date) {
    final d = DateTime(date.year, date.month, date.day + adjustDays);
    try {
      final h = HijriCalendar.fromDate(d);
      return HijriDate(h.hYear, h.hMonth, h.hDay);
    } catch (_) {
      return _tabular(d);
    }
  }

  DateTime toGregorian(int year, int month, int day) {
    try {
      final g = HijriCalendar().hijriToGregorian(year, month, day);
      return DateTime(g.year, g.month, g.day - adjustDays);
    } catch (_) {
      // Outside the Umm al-Qura table range: tabular approximation.
      final jd = (11 * year + 3) ~/ 30 + 354 * year + 30 * month - (month - 1) ~/ 2 + day + 1948440 - 385;
      return _fromJulianDay(jd).subtract(Duration(days: adjustDays));
    }
  }

  String format(DateTime date, String languageCode) {
    final h = fromGregorian(date);
    final names = monthNames[languageCode] ?? monthNames['en']!;
    return switch (languageCode) {
      'ug' => '${h.year}-يىلى ${names[h.month - 1]} ${h.day}',
      _ => '${h.day} ${names[h.month - 1]} ${h.year}',
    };
  }

  // Tabular Islamic calendar fallback (Kuwaiti algorithm).
  static HijriDate _tabular(DateTime d) {
    final jd = _julianDay(d);
    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
    final m = (24 * l) ~/ 709;
    final day = l - (709 * m) ~/ 24;
    final y = 30 * n + j - 30;
    return HijriDate(y, m, day);
  }

  static int _julianDay(DateTime d) {
    final a = (14 - d.month) ~/ 12;
    final y = d.year + 4800 - a;
    final m = d.month + 12 * a - 3;
    return d.day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
  }

  static DateTime _fromJulianDay(int jd) {
    final a = jd + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - 146097 * b ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - 1461 * d ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    return DateTime(100 * b + d - 4800 + m ~/ 10, m + 3 - 12 * (m ~/ 10), e - (153 * m + 2) ~/ 5 + 1);
  }
}

/// Holiday regions the user can enable.
enum HolidayRegion { islamic, uyghur, turkey, international }

/// Holiday identifiers (localised in the UI via ARB keys `hol*`).
enum HolidayId {
  newYear,
  womensDay,
  nowruz,
  labourDay,
  trSovereignty,
  trYouth,
  trDemocracy,
  trVictory,
  trRepublic,
  islamicNewYear,
  ashura,
  mawlid,
  ramadanStart,
  laylatAlQadr,
  eidAlFitr,
  arafah,
  eidAlAdha,
}

class Holiday {
  const Holiday(this.id, this.date, {this.religious = false});
  final HolidayId id;
  final DateTime date;
  final bool religious;
}

/// Official and religious holidays for a Gregorian year.
class HolidayService {
  const HolidayService({this.hijri = const HijriService()});
  final HijriService hijri;

  List<Holiday> holidaysFor(int year, Set<HolidayRegion> regions) {
    final out = <Holiday>[];
    if (regions.contains(HolidayRegion.international) || regions.contains(HolidayRegion.turkey)) {
      out.add(Holiday(HolidayId.newYear, DateTime(year, 1, 1)));
      out.add(Holiday(HolidayId.labourDay, DateTime(year, 5, 1)));
    }
    if (regions.contains(HolidayRegion.international) || regions.contains(HolidayRegion.uyghur)) {
      out.add(Holiday(HolidayId.womensDay, DateTime(year, 3, 8)));
    }
    if (regions.contains(HolidayRegion.uyghur) || regions.contains(HolidayRegion.international)) {
      out.add(Holiday(HolidayId.nowruz, DateTime(year, 3, 21)));
    }
    if (regions.contains(HolidayRegion.turkey)) {
      out.addAll([
        Holiday(HolidayId.trSovereignty, DateTime(year, 4, 23)),
        Holiday(HolidayId.trYouth, DateTime(year, 5, 19)),
        Holiday(HolidayId.trDemocracy, DateTime(year, 7, 15)),
        Holiday(HolidayId.trVictory, DateTime(year, 8, 30)),
        Holiday(HolidayId.trRepublic, DateTime(year, 10, 29)),
      ]);
    }
    if (regions.contains(HolidayRegion.islamic)) {
      // A Gregorian year spans two Hijri years.
      final startH = hijri.fromGregorian(DateTime(year, 1, 1)).year;
      for (final hy in [startH, startH + 1]) {
        void add(HolidayId id, int m, int d) {
          final g = hijri.toGregorian(hy, m, d);
          if (g.year == year) out.add(Holiday(id, g, religious: true));
        }

        add(HolidayId.islamicNewYear, 1, 1);
        add(HolidayId.ashura, 1, 10);
        add(HolidayId.mawlid, 3, 12);
        add(HolidayId.ramadanStart, 9, 1);
        add(HolidayId.laylatAlQadr, 9, 27);
        add(HolidayId.eidAlFitr, 10, 1);
        add(HolidayId.arafah, 12, 9);
        add(HolidayId.eidAlAdha, 12, 10);
      }
    }
    out.sort((a, b) => a.date.compareTo(b.date));
    return out;
  }
}
