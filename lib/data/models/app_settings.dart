import 'package:material_ui/material_ui.dart' show ThemeMode;

/// The four persona workspaces.
enum UserRole { manager, employee, teacher, student }

enum PrayerMethod { muslimWorldLeague, turkiye, karachi, ummAlQura, egyptian, northAmerica, dubai, moonsightingCommittee }

class AppSettings {
  const AppSettings({
    this.languageCode,
    this.themeMode = ThemeMode.system,
    this.role = UserRole.student,
    this.onboarded = false,
    this.homeName = 'Ürümqi',
    this.homeLatitude = 43.8256,
    this.homeLongitude = 87.6168,
    this.prayerMethod = PrayerMethod.muslimWorldLeague,
    this.hanafi = true,
    this.adhanReminders = false,
    this.showHijri = true,
    this.showDailyVerse = true,
    this.workdayStartHour = 8,
    this.workdayEndHour = 21,
    this.focusMinutes = 25,
    this.breakMinutes = 5,
  });

  /// `null` = follow the device language.
  final String? languageCode;
  final ThemeMode themeMode;
  final UserRole role;
  final bool onboarded;
  final String homeName;
  final double homeLatitude;
  final double homeLongitude;
  final PrayerMethod prayerMethod;
  final bool hanafi;
  final bool adhanReminders;
  final bool showHijri;

  /// Show a Qur'an verse / dua card on the daily planner.
  final bool showDailyVerse;

  /// Window the auto-scheduler may use.
  final int workdayStartHour;
  final int workdayEndHour;
  final int focusMinutes;
  final int breakMinutes;

  AppSettings copyWith({
    String? languageCode,
    bool clearLanguage = false,
    ThemeMode? themeMode,
    UserRole? role,
    bool? onboarded,
    String? homeName,
    double? homeLatitude,
    double? homeLongitude,
    PrayerMethod? prayerMethod,
    bool? hanafi,
    bool? adhanReminders,
    bool? showHijri,
    bool? showDailyVerse,
    int? workdayStartHour,
    int? workdayEndHour,
    int? focusMinutes,
    int? breakMinutes,
  }) =>
      AppSettings(
        languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
        themeMode: themeMode ?? this.themeMode,
        role: role ?? this.role,
        onboarded: onboarded ?? this.onboarded,
        homeName: homeName ?? this.homeName,
        homeLatitude: homeLatitude ?? this.homeLatitude,
        homeLongitude: homeLongitude ?? this.homeLongitude,
        prayerMethod: prayerMethod ?? this.prayerMethod,
        hanafi: hanafi ?? this.hanafi,
        adhanReminders: adhanReminders ?? this.adhanReminders,
        showHijri: showHijri ?? this.showHijri,
        showDailyVerse: showDailyVerse ?? this.showDailyVerse,
        workdayStartHour: workdayStartHour ?? this.workdayStartHour,
        workdayEndHour: workdayEndHour ?? this.workdayEndHour,
        focusMinutes: focusMinutes ?? this.focusMinutes,
        breakMinutes: breakMinutes ?? this.breakMinutes,
      );

  Map<String, dynamic> toJson() => {
        'languageCode': languageCode,
        'themeMode': themeMode.name,
        'role': role.name,
        'onboarded': onboarded,
        'homeName': homeName,
        'homeLatitude': homeLatitude,
        'homeLongitude': homeLongitude,
        'prayerMethod': prayerMethod.name,
        'hanafi': hanafi,
        'adhanReminders': adhanReminders,
        'showHijri': showHijri,
        'showDailyVerse': showDailyVerse,
        'workdayStartHour': workdayStartHour,
        'workdayEndHour': workdayEndHour,
        'focusMinutes': focusMinutes,
        'breakMinutes': breakMinutes,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    const d = AppSettings();
    return AppSettings(
      languageCode: j['languageCode'] as String?,
      themeMode: ThemeMode.values.asNameMap()[j['themeMode']] ?? d.themeMode,
      role: UserRole.values.asNameMap()[j['role']] ?? d.role,
      onboarded: j['onboarded'] as bool? ?? false,
      homeName: j['homeName'] as String? ?? d.homeName,
      homeLatitude: (j['homeLatitude'] as num?)?.toDouble() ?? d.homeLatitude,
      homeLongitude: (j['homeLongitude'] as num?)?.toDouble() ?? d.homeLongitude,
      prayerMethod: PrayerMethod.values.asNameMap()[j['prayerMethod']] ?? d.prayerMethod,
      hanafi: j['hanafi'] as bool? ?? d.hanafi,
      adhanReminders: j['adhanReminders'] as bool? ?? false,
      showHijri: j['showHijri'] as bool? ?? true,
      showDailyVerse: j['showDailyVerse'] as bool? ?? true,
      workdayStartHour: (j['workdayStartHour'] as num?)?.toInt() ?? d.workdayStartHour,
      workdayEndHour: (j['workdayEndHour'] as num?)?.toInt() ?? d.workdayEndHour,
      focusMinutes: (j['focusMinutes'] as num?)?.toInt() ?? d.focusMinutes,
      breakMinutes: (j['breakMinutes'] as num?)?.toInt() ?? d.breakMinutes,
    );
  }
}
