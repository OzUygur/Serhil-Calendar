import 'package:adhan_dart/adhan_dart.dart';

import '../data/models/app_settings.dart';

enum PrayerName { fajr, sunrise, dhuhr, asr, maghrib, isha }

class PrayerTime {
  const PrayerTime(this.name, this.time);
  final PrayerName name;
  final DateTime time;
}

/// Location-accurate daily prayer times (ناماز ۋاقىتلىرى) via `adhan_dart`.
class PrayerService {
  const PrayerService();

  static CalculationParameters parametersFor(PrayerMethod method) => switch (method) {
        PrayerMethod.muslimWorldLeague => CalculationMethodParameters.muslimWorldLeague(),
        PrayerMethod.turkiye => CalculationMethodParameters.turkiye(),
        PrayerMethod.karachi => CalculationMethodParameters.karachi(),
        PrayerMethod.ummAlQura => CalculationMethodParameters.ummAlQura(),
        PrayerMethod.egyptian => CalculationMethodParameters.egyptian(),
        PrayerMethod.northAmerica => CalculationMethodParameters.northAmerica(),
        PrayerMethod.dubai => CalculationMethodParameters.dubai(),
        PrayerMethod.moonsightingCommittee => CalculationMethodParameters.moonsightingCommittee(),
      };

  List<PrayerTime> timesFor({
    required DateTime date,
    required double latitude,
    required double longitude,
    PrayerMethod method = PrayerMethod.muslimWorldLeague,
    bool hanafi = true,
  }) {
    final params = parametersFor(method)..madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
    final t = PrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      coordinates: Coordinates(latitude, longitude),
      calculationParameters: params,
      precision: true,
    );
    return [
      PrayerTime(PrayerName.fajr, t.fajr.toLocal()),
      PrayerTime(PrayerName.sunrise, t.sunrise.toLocal()),
      PrayerTime(PrayerName.dhuhr, t.dhuhr.toLocal()),
      PrayerTime(PrayerName.asr, t.asr.toLocal()),
      PrayerTime(PrayerName.maghrib, t.maghrib.toLocal()),
      PrayerTime(PrayerName.isha, t.isha.toLocal()),
    ];
  }

  /// The next prayer after [now] (looks into tomorrow after Isha).
  PrayerTime nextPrayer({
    required DateTime now,
    required double latitude,
    required double longitude,
    PrayerMethod method = PrayerMethod.muslimWorldLeague,
    bool hanafi = true,
  }) {
    for (final offset in [0, 1]) {
      final day = DateTime(now.year, now.month, now.day + offset);
      final list = timesFor(date: day, latitude: latitude, longitude: longitude, method: method, hanafi: hanafi);
      for (final p in list) {
        if (p.name != PrayerName.sunrise && p.time.isAfter(now)) return p;
      }
    }
    throw StateError('unreachable');
  }

  /// Qibla bearing in degrees from true north.
  double qibla(double latitude, double longitude) => Qibla.qibla(Coordinates(latitude, longitude));
}
