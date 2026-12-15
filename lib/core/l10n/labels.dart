import 'package:material_ui/material_ui.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/habit.dart';
import '../../data/models/recurrence.dart';
import '../../data/models/shared_calendar.dart';
import '../../data/models/task_item.dart';
import '../../l10n/app_localizations.dart';
import '../../services/hijri_service.dart';
import '../../services/prayer_service.dart';
import '../../services/weather_commute_service.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

/// Human-readable, localised labels for enums.
extension EnumLabels on AppLocalizations {
  String categoryLabel(EventCategory c) => switch (c) {
        EventCategory.work => catWork,
        EventCategory.study => catStudy,
        EventCategory.family => catFamily,
        EventCategory.health => catHealth,
        EventCategory.rest => catRest,
        EventCategory.personal => catPersonal,
      };

  String kindLabel(ReminderKind k) => switch (k) {
        ReminderKind.general => kindGeneral,
        ReminderKind.meeting => kindMeeting,
        ReminderKind.medication => kindMedication,
        ReminderKind.birthday => kindBirthday,
        ReminderKind.bill => kindBill,
        ReminderKind.classPeriod => kindClass,
        ReminderKind.exam => kindExam,
        ReminderKind.prayer => kindPrayer,
      };

  String soundLabel(AlarmSound s) => switch (s) {
        AlarmSound.systemDefault => soundSystem,
        AlarmSound.chime => soundChime,
        AlarmSound.bell => soundBell,
        AlarmSound.alarm => soundAlarm,
        AlarmSound.adhan => soundAdhan,
      };

  String travelLabel(TravelMode m) => switch (m) {
        TravelMode.driving => travelDriving,
        TravelMode.transit => travelTransit,
        TravelMode.walking => travelWalking,
        TravelMode.cycling => travelCycling,
      };

  String priorityLabel(TaskPriority p) => switch (p) {
        TaskPriority.low => priorityLow,
        TaskPriority.medium => priorityMedium,
        TaskPriority.high => priorityHigh,
        TaskPriority.critical => priorityCritical,
      };

  String roleLabel(UserRole r) => switch (r) {
        UserRole.manager => roleManager,
        UserRole.employee => roleEmployee,
        UserRole.teacher => roleTeacher,
        UserRole.student => roleStudent,
      };

  String roleDescription(UserRole r) => switch (r) {
        UserRole.manager => roleManagerDesc,
        UserRole.employee => roleEmployeeDesc,
        UserRole.teacher => roleTeacherDesc,
        UserRole.student => roleStudentDesc,
      };

  String calendarRoleLabel(CalendarRole r) => switch (r) {
        CalendarRole.owner => roleOwner,
        CalendarRole.editor => roleEditor,
        CalendarRole.viewer => roleViewer,
      };

  String sharedKindLabel(SharedCalendarKind k) => switch (k) {
        SharedCalendarKind.family => calFamily,
        SharedCalendarKind.classroom => calClassroom,
        SharedCalendarKind.department => calDepartment,
      };

  String prayerLabel(PrayerName p) => switch (p) {
        PrayerName.fajr => fajr,
        PrayerName.sunrise => sunrise,
        PrayerName.dhuhr => dhuhr,
        PrayerName.asr => asr,
        PrayerName.maghrib => maghrib,
        PrayerName.isha => isha,
      };

  String weatherLabel(WeatherCondition c) => switch (c) {
        WeatherCondition.clear => wxClear,
        WeatherCondition.cloudy => wxCloudy,
        WeatherCondition.fog => wxFog,
        WeatherCondition.drizzle => wxDrizzle,
        WeatherCondition.rain => wxRain,
        WeatherCondition.snow => wxSnow,
        WeatherCondition.storm => wxStorm,
      };

  String quadrantLabel(EisenhowerQuadrant q) => switch (q) {
        EisenhowerQuadrant.doNow => qDoNow,
        EisenhowerQuadrant.schedule => qSchedule,
        EisenhowerQuadrant.delegate => qDelegate,
        EisenhowerQuadrant.eliminate => qEliminate,
      };

  String quadrantSub(EisenhowerQuadrant q) => switch (q) {
        EisenhowerQuadrant.doNow => qDoNowSub,
        EisenhowerQuadrant.schedule => qScheduleSub,
        EisenhowerQuadrant.delegate => qDelegateSub,
        EisenhowerQuadrant.eliminate => qEliminateSub,
      };

  String recurrenceLabel(RecurrenceRule? r) {
    if (r == null) return repeatNone;
    if (r.isWeekdaysPreset) return repeatWeekdays;
    return switch (r.frequency) {
      RecurrenceFrequency.daily => repeatDaily,
      RecurrenceFrequency.weekly => repeatWeekly,
      RecurrenceFrequency.monthly => repeatMonthly,
      RecurrenceFrequency.yearly => repeatYearly,
    };
  }

  String reminderLabel(int minutes) => switch (minutes) {
        0 => atStart,
        60 => hourBefore,
        1440 => dayBefore,
        _ => minutesBefore(minutes),
      };

  String holidayLabel(HolidayId id) => switch (id) {
        HolidayId.newYear => holNewYear,
        HolidayId.womensDay => holWomensDay,
        HolidayId.nowruz => holNowruz,
        HolidayId.labourDay => holLabourDay,
        HolidayId.trSovereignty => holTrSovereignty,
        HolidayId.trYouth => holTrYouth,
        HolidayId.trDemocracy => holTrDemocracy,
        HolidayId.trVictory => holTrVictory,
        HolidayId.trRepublic => holTrRepublic,
        HolidayId.islamicNewYear => holIslamicNewYear,
        HolidayId.ashura => holAshura,
        HolidayId.mawlid => holMawlid,
        HolidayId.ramadanStart => holRamadanStart,
        HolidayId.laylatAlQadr => holLaylatAlQadr,
        HolidayId.eidAlFitr => holEidAlFitr,
        HolidayId.arafah => holArafah,
        HolidayId.eidAlAdha => holEidAlAdha,
      };
}

IconData categoryIcon(EventCategory c) => switch (c) {
      EventCategory.work => Icons.work_outline,
      EventCategory.study => Icons.school_outlined,
      EventCategory.family => Icons.family_restroom,
      EventCategory.health => Icons.favorite_outline,
      EventCategory.rest => Icons.spa_outlined,
      EventCategory.personal => Icons.person_outline,
    };

IconData kindIcon(ReminderKind k) => switch (k) {
      ReminderKind.general => Icons.event_outlined,
      ReminderKind.meeting => Icons.groups_outlined,
      ReminderKind.medication => Icons.medication_outlined,
      ReminderKind.birthday => Icons.cake_outlined,
      ReminderKind.bill => Icons.receipt_long_outlined,
      ReminderKind.classPeriod => Icons.menu_book_outlined,
      ReminderKind.exam => Icons.assignment_outlined,
      ReminderKind.prayer => Icons.mosque_outlined,
    };

IconData habitIcon(HabitIcon i) => switch (i) {
      HabitIcon.study => Icons.menu_book,
      HabitIcon.exercise => Icons.fitness_center,
      HabitIcon.water => Icons.water_drop,
      HabitIcon.reading => Icons.auto_stories,
      HabitIcon.prayer => Icons.mosque,
      HabitIcon.sleep => Icons.bedtime,
      HabitIcon.walk => Icons.directions_walk,
      HabitIcon.custom => Icons.check_circle,
    };

IconData weatherIcon(WeatherCondition c) => switch (c) {
      WeatherCondition.clear => Icons.wb_sunny_outlined,
      WeatherCondition.cloudy => Icons.cloud_outlined,
      WeatherCondition.fog => Icons.foggy,
      WeatherCondition.drizzle => Icons.grain,
      WeatherCondition.rain => Icons.umbrella_outlined,
      WeatherCondition.snow => Icons.ac_unit,
      WeatherCondition.storm => Icons.thunderstorm_outlined,
    };

IconData travelIcon(TravelMode m) => switch (m) {
      TravelMode.driving => Icons.directions_car_outlined,
      TravelMode.transit => Icons.directions_bus_outlined,
      TravelMode.walking => Icons.directions_walk,
      TravelMode.cycling => Icons.directions_bike,
    };
