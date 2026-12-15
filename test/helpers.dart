import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kalindar/app.dart';
import 'package:kalindar/features/splash/app_splash.dart';
import 'package:kalindar/data/models/app_settings.dart';
import 'package:kalindar/data/repositories/demo_seeder.dart';
import 'package:kalindar/data/repositories/providers.dart';
import 'package:kalindar/data/store/json_store.dart';
import 'package:kalindar/services/notification_service.dart';
import 'package:kalindar/services/weather_commute_service.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed "now" for deterministic tests: Tuesday 15 Dec 2026, 10:20.
final testNow = DateTime(2026, 12, 15, 10, 20);

class FakeNotifications extends NotificationService {
  final List<PlannedAlert> scheduled = [];
  @override
  Future<void> init({required AlertLabels labels}) async {}
  @override
  Future<bool> requestPermissions() async => true;
  @override
  Future<void> replaceAll(List<PlannedAlert> alerts) async => scheduled
    ..clear()
    ..addAll(alerts);
  @override
  Future<void> schedule(PlannedAlert a) async => scheduled.add(a);
  @override
  Future<void> showNow(PlannedAlert a) async {}
}

class FakeWeather extends WeatherService {
  @override
  Future<HourlyWeather?> at(double lat, double lng, DateTime at) async =>
      HourlyWeather(time: at, temperatureC: -6, condition: WeatherCondition.snow, precipitationProbability: 70);
}

/// Builds a seeded store for [role] in [lang].
MemoryJsonStore seededStore({required UserRole role, required String lang, ThemeMode theme = ThemeMode.light}) {
  final store = MemoryJsonStore();
  final settings = AppSettings(languageCode: lang, role: role, onboarded: true, themeMode: theme);
  store.writeDoc('settings', settings.toJson());
  final seed = DemoSeeder(lang, testNow).build(role);
  for (final e in seed.events) {
    store.put('events', e.id, e.toJson());
  }
  for (final t in seed.tasks) {
    store.put('tasks', t.id, t.toJson());
  }
  for (final g in seed.goals) {
    store.put('goals', g.id, g.toJson());
  }
  for (final h in seed.habits) {
    store.put('habits', h.id, h.toJson());
  }
  for (final c in seed.calendars) {
    store.put('calendars', c.id, c.toJson());
  }
  for (final j in seed.journal) {
    store.put('journal', j.id, j.toJson());
  }
  return store;
}

Widget testApp(JsonStore store, {FakeNotifications? notifications, bool splash = false}) => ProviderScope(
      overrides: [
        jsonStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(() => testNow),
        notificationServiceProvider.overrideWithValue(notifications ?? FakeNotifications()),
        weatherServiceProvider.overrideWithValue(FakeWeather()),
        selectedDateProvider.overrideWithBuild((ref, notifier) => DateTime(testNow.year, testNow.month, testNow.day)),
        if (!splash) splashEnabledProvider.overrideWithValue(false),
      ],
      child: const KalindarApp(),
    );

bool _fontsLoaded = false;

/// Loads real fonts so screenshots show text instead of boxes.
Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await initializeDateFormatting();
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter-sdk/flutter';
  final material = '$sdk/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final f = File(p);
      if (f.existsSync()) loader.addFont(Future.value(ByteData.view(f.readAsBytesSync().buffer)));
    }
    await loader.load();
  }

  await load('Roboto', ['$material/Roboto-Regular.ttf', '$material/Roboto-Medium.ttf', '$material/Roboto-Bold.ttf', '$material/Roboto-Black.ttf', '$material/Roboto-Light.ttf']);
  await load('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  await load('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic.ttf']);
  await load('UKIJTuz', ['assets/fonts/UKIJTuz.ttf']);
}
