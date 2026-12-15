# Kalindar — Smart Calendar, Goals & Tasks (Flutter)

An offline-first calendar, goal and task manager for iOS and Android in **Uyghur (RTL)**, **English** and **Turkish**. Its visual language comes from the printed *2027 كالېندار*: navy numerals, a sky-blue crescent, lime rules, rose weekends, Monday-first weeks, the traditional Uyghur month names (قەھرىتان … كۆنەك) and the "goals for this year" box.

| Today (manager, en) | Day timeline (student, ug, RTL) | Week (employee, tr, OLED dark) |
|---|---|---|
| ![](test/screenshots/01_today_manager_en.png) | ![](test/screenshots/03_day_timeline_ug.png) | ![](test/screenshots/04_week_tr_dark.png) |
| **Month + Hijri (ug)** | **Year planner (ug)** | **Voice / natural-language quick add (ug)** |
| ![](test/screenshots/06_month_ug.png) | ![](test/screenshots/07_year_ug.png) | ![](test/screenshots/11_quick_add_ug.png) |

More in [`test/screenshots/`](test/screenshots): timetable, Eisenhower matrix, goals, insights, agenda and English quick add.

---

## Run it

```bash
flutter pub get
```

```bash
flutter run
```

On first launch, choose a language and a workspace (Manager, Employee, Teacher or Student). If *Start with sample data* is on, the app seeds realistic demo data for that role. In **Settings** you can reload it or delete all data.

Requires Flutter 3.50+ / Dart 3.14+. Material widgets come from `package:material_ui`, the new home of `flutter/material.dart`. Android minSdk is 23; iOS needs 13+ (17+ for the widget).

### Tests

```bash
flutter analyze
```

```bash
flutter test
```

The suite has 38 tests:
- the natural-language parser in all 3 languages
- recurrence and single-instance exceptions, conflict detection, the auto-scheduler, sync merge, habit streaks
- Hijri dates, holidays and prayer times, commute and weather, ICS export
- widget smoke tests: boots in ug/en/tr, checks RTL direction, renders every view and tab without layout errors, and swipe-to-complete

To regenerate the screenshots above (real fonts, real shadows):

```bash
KALINDAR_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
```

---

## Architecture

Feature-first, **Riverpod 3** (Notifier and family providers, no codegen), offline-first.

```
lib/
  main.dart                 open Hive → ProviderScope
  app.dart                  MaterialApp, locales, themes, onboarding gate
  core/
    theme/                  Brand colours, light + OLED-dark themes, category palette
    l10n/                   Uyghur RTL fix, enum → localized label helpers
    utils/                  DateText (hand-rolled Uyghur dates), haptics
    widgets/                ProgressRing, Pill, SectionHeader, EmptyState…
  data/
    models/                 CalendarEvent, RecurrenceRule, TaskItem, Goal/Milestone,
                            Habit, SharedCalendar/roles, AppSettings
    store/                  JsonStore (Hive CE boxes / in-memory for tests)
    sync/                   SyncBackend interface, last-write-wins merge
    repositories/           all providers + notifiers, demo seeder per role
  services/                 pure Dart logic, unit-tested:
    quick_add_parser        "ئەتە سائەت 3 تە دوختۇرغا بارىمەن" → event
    recurrence_expander     RRULE-style expansion, exceptions, conflict detector
    auto_scheduler          places tasks into free time before deadlines
    notification_service    alarms, channels, sounds, snooze, full-screen alarms
    weather_commute_service Open-Meteo + traffic → "Leave by 2:41 PM"
    prayer_service          adhan_dart times, Qibla
    hijri_service           Umm al-Qura Hijri + holiday catalogue
    ics_exporter            RFC 5545 export
    integrations_service    device calendar, contact birthdays, email, GPS, home widget
    voice_input_service     speech_to_text (ug → tr → en locale fallback)
  features/
    shell/  today/  calendar/(views)  tasks/  goals/  habits/  focus/
    quick_add/  events/  insights/  prayer/  shared/  integrations/
    settings/  onboarding/
  l10n/app_{en,tr,ug}.arb   317 keys each
```

### Data and sync

- Every record implements `Syncable` (`id`, `updatedAt`, `deleted`). Records are stored as JSON in Hive CE boxes (IndexedDB on the web), with no code generation. Boxes are opened once at startup, so reads are synchronous.
- Deletes are **tombstones**, so they sync.
- **Without an account nothing leaves the device.** After signing in (Drawer → *Account & sync*), `SyncController` runs `SyncRunner`:
  - Every local edit marks the record in an outbox (`SyncLedger`).
  - It pulls each collection from its server cursor (last-write-wins on `updatedAt`), then pushes the outbox.
  - Records where the server copy wins are replaced locally.
- Sync triggers: 3 s after an edit, on start and resume, and every 2 minutes while the app is open.
- **Server** (`server/`): Dart `shelf` + SQLite, built to a native binary in Docker. It provides:
  - Accounts with PBKDF2 passwords and JWTs; password changes revoke old tokens.
  - Per-user tasks, goals, habits and journal.
  - Shared calendars and their events, with owner/editor/viewer roles enforced on the server. Members are matched by e-mail, and new members receive existing events.
  - Account deletion and rate limiting.
- **Deployment** (`deploy/`): `docker compose` with Caddy (automatic HTTPS), the Flutter web app and the API. `setup-vps.sh` sets up an Ubuntu VPS in one command. Step-by-step guide in Turkish: **[YAYINLAMA.md](YAYINLAMA.md)**.
- `SyncBackend` stays an interface, so the app can target another backend (Supabase, Firestore…) by overriding `syncBackendProvider`.

Run the server locally:

```bash
cd server && dart pub get && JWT_SECRET=$(openssl rand -hex 32) DB_PATH=/tmp/k.db dart run bin/server.dart
```

```bash
flutter run --dart-define=KALINDAR_API=http://10.0.2.2:8080
```

---

## Features

| Area | What's there |
|---|---|
| **Views** | Day timeline, Week, Timetable (periods × weekdays), Month (with Hijri day numbers and holiday stars), Agenda and Year (the printed calendar look plus the goals box). Long-press drag-and-drop moves events and tasks; swipe between days, weeks or months. |
| **Quick add** | Natural language in en/tr/ug: relative days, weekdays, dates, traditional and international Uyghur month names, times with سائەت/saat/at, day parts, durations, recurrence ("every Monday" / "her pazartesi" / "ھەر دۈشەنبە"), and category and reminder-type keywords. Shows a live preview; voice input via the FAB (long-press opens it listening). |
| **Conflicts and AI scheduling** | Detected while you edit, with a **Find free slot** option; the Today card can resolve conflicts in one tap (with undo). **Auto-schedule** puts open tasks into free time before their due dates, by Eisenhower priority, splitting long tasks into ≥25-minute chunks. You see the plan before it is applied. |
| **Recurring events** | Daily, weekly (custom weekdays), monthly and yearly, with count or until. Edit, move or delete **this event only** or **the whole series**. |
| **Alarms** | Per-type channels: meeting, medication, birthday, bill, class, exam, prayer. Sounds: chime, bell, alarm, adhan. *Persistent alarm* = full-screen intent plus a repeating sound. Snooze and Dismiss actions; alarms are re-armed after reboot. |
| **Time to leave** | Home location (GPS or a preset city), Open-Meteo hourly forecast and travel time (traffic heuristic with a rush-hour factor). Snow or storms add a buffer: "Leave by 2:41 PM · 14 min travel". |
| **Goals → tasks** | Goals with milestones and linked tasks show progress. **Schedule next step** creates a task and auto-places it. |
| **Tasks** | List, Eisenhower matrix (drag between quadrants) and Done tabs. Swipe to complete or move to tomorrow, with undo. Pomodoro focus timer. |
| **Habits** | Daily rings with check-in counts and streaks. |
| **Personas** | Manager: team workload, delegated tasks, conflicts, milestones. Employee: top priorities and focus. Teacher: classes, lesson prep, exams, class calendar. Student: exam countdowns, study streak, classes. |
| **Islamic** | Hijri dates (adjustable), Islamic holidays, prayer times by method (MWL, Diyanet, Umm al-Qura, ISNA, Egypt, Karachi, Dubai, Moonsighting; Hanafi Asr), Qibla, adhan reminders. |
| **Holidays** | International, Uyghur (Noruz, Rozi/Qurban Heyt) and Turkey. |
| **Daily planner** | Day progress bar (priorities + tasks + habits), verse & dua of the day (Arabic + ug/tr/en), top-3 priorities with stars, water bottle, gratitude ×3, "don't forget" notes, learning summary for students/teachers, confetti on completion. |
| **Accounts & sync** | E-mail sign-up on your own server, multi-device sync, merge-or-replace on first sign-in, change password, in-app account deletion, JSON backup export/import. |
| **Shared calendars** | Family, team and class calendars with owner/editor/viewer roles enforced by the server, invites by e-mail and a sync status card. |
| **Integrations** | Device calendar import/export, contact birthdays, emailing the agenda, `.ics` share, home-screen widget (Android and iOS). |
| **Insights** | Planned vs completed (fl_chart, with a table toggle), time by category, goal and habit progress. |
| **Themes** | Light, and true-black **OLED dark** with stepped surfaces; categorical colours validated for colour-blind safety in both modes. |

---

## Platform setup (already done)

**Android** (`android/app`):
- Manifest permissions: notifications, exact alarms, full-screen intent, boot, location, microphone, calendar, contacts.
- flutter_local_notifications receivers.
- Core-library desugaring and ProGuard keep rules.
- Notification tones in `res/raw` (kept from shrinking).
- `KalindarWidgetProvider` with its layout.

**iOS** (`ios/Runner`):
- Usage strings in `Info.plist` (location, microphone, speech, calendars, contacts).
- Background modes; 120 Hz enabled (`CADisableMinimumFrameDurationOnPhone`).
- `AppDelegate.swift` sets the notification-center delegate and registers plugins for the snooze isolate.

**Manual Xcode steps:**
1. Add `ios/Runner/Sounds/*.wav` to the Runner target.
2. Create the *KalindarWidget* extension from `ios/KalindarWidget/KalindarWidget.swift` (instructions are at the top of that file) and add the App Group `group.com.kalindar.kalindar` to both targets.

---

## Known limitations

- **Sync is polling-based** (on edit, on resume, every 2 min); there is no push channel yet. There is no e-mail password reset (needs SMTP).
- **Traffic** uses a heuristic (straight-line distance × 1.3, rush-hour factor). For live traffic, implement `TrafficProvider` (Google Distance Matrix, Mapbox, HERE…) and pass it via `CommuteService(traffic: …)` in `commuteServiceProvider`.
- **Sounds** are generated placeholder tones. `adhan.wav` is a short melodic motif, not a real adhan recording; replace it with a licensed recording (under 30 s on iOS).
- **Voice input in Uyghur** depends on the OS speech engine. Most devices have no `ug` recognizer, so the app falls back to Turkish or English recognition. Typed Uyghur quick add always works.
- **Prayer times** are shown in the device's time zone. If the home location is set to a city in another time zone, the times are correct instants but shown in local device time.
- No native builds were run in the development environment (no Android SDK or Xcode). The Dart side is verified by `flutter analyze` and the test suite.
