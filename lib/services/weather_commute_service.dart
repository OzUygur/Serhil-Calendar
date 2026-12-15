import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../data/models/calendar_event.dart';

enum WeatherCondition { clear, cloudy, fog, drizzle, rain, snow, storm }

class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperatureC,
    required this.condition,
    required this.precipitationProbability,
  });
  final DateTime time;
  final double temperatureC;
  final WeatherCondition condition;
  final int precipitationProbability;

  bool get isWet => condition == WeatherCondition.rain ||
      condition == WeatherCondition.drizzle ||
      condition == WeatherCondition.snow ||
      condition == WeatherCondition.storm;
}

/// Weather forecasts from Open-Meteo (free, no API key).
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  final Map<String, (DateTime, List<HourlyWeather>)> _cache = {};

  static WeatherCondition conditionFromWmo(int code) => switch (code) {
        0 || 1 => WeatherCondition.clear,
        2 || 3 => WeatherCondition.cloudy,
        45 || 48 => WeatherCondition.fog,
        >= 51 && <= 57 => WeatherCondition.drizzle,
        >= 61 && <= 67 || >= 80 && <= 82 => WeatherCondition.rain,
        >= 71 && <= 77 || 85 || 86 => WeatherCondition.snow,
        >= 95 => WeatherCondition.storm,
        _ => WeatherCondition.cloudy,
      };

  /// Parses an Open-Meteo `hourly` response (exposed for tests).
  static List<HourlyWeather> parseHourly(Map<String, dynamic> json) {
    final h = json['hourly'] as Map<String, dynamic>;
    final times = (h['time'] as List).cast<String>();
    final temps = (h['temperature_2m'] as List).cast<num>();
    final codes = (h['weather_code'] as List).cast<num>();
    final pp = (h['precipitation_probability'] as List?)?.map((e) => (e as num?)?.toInt() ?? 0).toList();
    return [
      for (var i = 0; i < times.length; i++)
        HourlyWeather(
          time: DateTime.parse(times[i]),
          temperatureC: temps[i].toDouble(),
          condition: conditionFromWmo(codes[i].toInt()),
          precipitationProbability: pp == null ? 0 : pp[i],
        ),
    ];
  }

  Future<List<HourlyWeather>> hourly(double lat, double lng) async {
    final key = '${lat.toStringAsFixed(2)},${lng.toStringAsFixed(2)}';
    final cached = _cache[key];
    if (cached != null && DateTime.now().difference(cached.$1) < const Duration(minutes: 30)) return cached.$2;
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lng',
      'hourly': 'temperature_2m,weather_code,precipitation_probability',
      'forecast_days': '7',
      'timezone': 'auto',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw http.ClientException('Weather ${res.statusCode}', uri);
    final list = parseHourly(jsonDecode(res.body) as Map<String, dynamic>);
    _cache[key] = (DateTime.now(), list);
    return list;
  }

  /// Forecast for the hour closest to [at], or `null` if out of range.
  Future<HourlyWeather?> at(double lat, double lng, DateTime at) async {
    final list = await hourly(lat, lng);
    HourlyWeather? best;
    for (final w in list) {
      if (best == null || (w.time.difference(at).abs() < best.time.difference(at).abs())) best = w;
    }
    if (best == null || best.time.difference(at).abs() > const Duration(hours: 2)) return null;
    return best;
  }
}

/// Real-time traffic providers plug in here (e.g. Google Distance Matrix,
/// Mapbox Directions, HERE). They need an API key, so the default is the
/// offline [HeuristicTrafficProvider].
abstract class TrafficProvider {
  Future<Duration> travelTime({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required TravelMode mode,
    required DateTime departAt,
  });
}

/// Offline estimate: great-circle distance × road factor ÷ typical speed,
/// slowed down during rush hours.
class HeuristicTrafficProvider implements TrafficProvider {
  const HeuristicTrafficProvider();

  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  static double speedKmh(TravelMode mode) => switch (mode) {
        TravelMode.driving => 32,
        TravelMode.transit => 22,
        TravelMode.cycling => 15,
        TravelMode.walking => 4.8,
      };

  static double rushHourFactor(DateTime t, TravelMode mode) {
    if (mode == TravelMode.walking || mode == TravelMode.cycling) return 1;
    if (t.weekday >= DateTime.saturday) return 1;
    final h = t.hour + t.minute / 60;
    return (h >= 7 && h < 9.5) || (h >= 17 && h < 19.5) ? 1.45 : 1;
  }

  @override
  Future<Duration> travelTime({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required TravelMode mode,
    required DateTime departAt,
  }) async {
    final km = distanceKm(fromLat, fromLng, toLat, toLng) * 1.3;
    final minutes = km / speedKmh(mode) * 60 * rushHourFactor(departAt, mode);
    final overhead = mode == TravelMode.transit ? 8 : (mode == TravelMode.driving ? 5 : 0);
    return Duration(minutes: (minutes + overhead).ceil());
  }
}

class CommutePlan {
  const CommutePlan({required this.travel, required this.leaveAt, this.weather, this.weatherDelay = Duration.zero});
  final Duration travel;
  final DateTime leaveAt;
  final HourlyWeather? weather;
  final Duration weatherDelay;
}

/// Combines location, traffic and weather into a "Time to leave" moment.
class CommuteService {
  const CommuteService({this.traffic = const HeuristicTrafficProvider(), this.bufferMinutes = 5});
  final TrafficProvider traffic;
  final int bufferMinutes;

  static Duration weatherPenalty(Duration travel, HourlyWeather? w) {
    if (w == null) return Duration.zero;
    final factor = switch (w.condition) {
      WeatherCondition.snow || WeatherCondition.storm => 0.35,
      WeatherCondition.rain => 0.2,
      WeatherCondition.drizzle || WeatherCondition.fog => 0.1,
      _ => 0.0,
    };
    return Duration(minutes: (travel.inMinutes * factor).ceil());
  }

  Future<CommutePlan?> plan({
    required CalendarEvent event,
    required DateTime start,
    required double fromLat,
    required double fromLng,
    HourlyWeather? weather,
  }) async {
    final loc = event.location;
    if (loc == null || !loc.hasCoordinates) return null;
    // First guess departure one hour early to pick the right traffic period.
    final travel = await traffic.travelTime(
      fromLat: fromLat,
      fromLng: fromLng,
      toLat: loc.latitude!,
      toLng: loc.longitude!,
      mode: event.travelMode,
      departAt: start.subtract(const Duration(hours: 1)),
    );
    final delay = weatherPenalty(travel, weather);
    final leaveAt = start.subtract(travel + delay + Duration(minutes: bufferMinutes));
    return CommutePlan(travel: travel + delay, leaveAt: leaveAt, weather: weather, weatherDelay: delay);
  }
}
