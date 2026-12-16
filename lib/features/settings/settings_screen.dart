import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/demo_seeder.dart';
import '../../data/repositories/providers.dart';
import '../../services/notification_service.dart';
import '../account/account_screen.dart';
import '../install/install_sheet.dart';
import 'backup.dart';
import '../today/today_screen.dart';

/// Native names, shown the same in every UI language.
const languageNames = {'ug': 'ئۇيغۇرچە', 'en': 'English', 'tr': 'Türkçe'};

/// Preset home cities (used when GPS is off) for prayer times & commute.
const presetCities = <(String, double, double)>[
  ('Ürümqi · ئۈرۈمچى', 43.8256, 87.6168),
  ('Kashgar · قەشقەر', 39.4704, 75.9897),
  ('Hotan · خوتەن', 37.1142, 79.9225),
  ('Ghulja · غۇلجا', 43.9168, 81.3242),
  ('Istanbul', 41.0082, 28.9784),
  ('Ankara', 39.9334, 32.8597),
  ('Almaty', 43.2220, 76.8512),
  ('Washington, DC', 38.9072, -77.0369),
  ('Munich', 48.1351, 11.5820),
];

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: Icon(ref.watch(accountProvider) == null ? Icons.cloud_off_outlined : Icons.cloud_done_outlined),
            title: Text(l.account),
            subtitle: Text(ref.watch(accountProvider)?.email ?? l.signInToShare),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen())),
          ),
          if (canOfferInstall(ref))
            ListTile(
              leading: const Icon(Icons.install_mobile_rounded),
              title: Text(l.installApp),
              subtitle: Text(l.installAppBody, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showInstallSheet(context),
            ),
          _header(context, l.language),
          // Instant language switch: the whole tree rebuilds and mirrors.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InputDecorator(
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: s.languageCode ?? '',
                  items: [
                    DropdownMenuItem(value: '', child: Text(l.systemLanguage)),
                    for (final e in languageNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) {
                    Haptics.tap();
                    notifier.update((x) => v == null || v.isEmpty ? x.copyWith(clearLanguage: true) : x.copyWith(languageCode: v));
                  },
                ),
              ),
            ),
          ),
          _header(context, l.theme),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto), label: Text(l.themeSystem)),
                ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined), label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined), label: Text(l.themeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => notifier.update((x) => x.copyWith(themeMode: v.first)),
            ),
          ),
          _header(context, l.myRole),
          for (final r in UserRole.values)
            ListTile(
              leading: Icon(roleIcon(r)),
              title: Text(l.roleLabel(r)),
              subtitle: Text(l.roleDescription(r)),
              trailing: r == s.role ? const Icon(Icons.check_circle) : null,
              onTap: () => notifier.update((x) => x.copyWith(role: r)),
            ),
          _header(context, l.homeLocation),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: Text(l.useCurrentLocation),
            subtitle: Text('${s.homeName} (${s.homeLatitude.toStringAsFixed(3)}, ${s.homeLongitude.toStringAsFixed(3)})'),
            onTap: () async {
              final p = await ref.read(locationServiceProvider).current();
              if (p == null) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.permissionDenied)));
                return;
              }
              notifier.update((x) => x.copyWith(homeLatitude: p.latitude, homeLongitude: p.longitude, homeName: 'GPS'));
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final c in presetCities)
                ChoiceChip(
                  label: Text(c.$1),
                  selected: s.homeName == c.$1,
                  onSelected: (_) => notifier.update((x) => x.copyWith(homeName: c.$1, homeLatitude: c.$2, homeLongitude: c.$3)),
                ),
            ]),
          ),
          _header(context, l.hijriCalendar),
          SwitchListTile(
            secondary: const Icon(Icons.nightlight_outlined),
            title: Text(l.showHijri),
            value: s.showHijri,
            onChanged: (v) => notifier.update((x) => x.copyWith(showHijri: v)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.menu_book_outlined),
            title: Text(l.showDailyVerse),
            subtitle: Text(l.showDailyVerseBody),
            value: s.showDailyVerse,
            onChanged: (v) => notifier.update((x) => x.copyWith(showDailyVerse: v)),
          ),
          _header(context, l.workHours),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RangeSlider(
              values: RangeValues(s.workdayStartHour.toDouble(), s.workdayEndHour.toDouble()),
              min: 5,
              max: 23,
              divisions: 18,
              labels: RangeLabels('${s.workdayStartHour}:00', '${s.workdayEndHour}:00'),
              onChanged: (v) => notifier.update((x) => x.copyWith(workdayStartHour: v.start.round(), workdayEndHour: v.end.round())),
            ),
          ),
          _header(context, l.notifications),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Text(l.enableNotifications),
            onTap: () => ref.read(notificationServiceProvider).requestPermissions(),
          ),
          ListTile(
            leading: const Icon(Icons.alarm),
            title: Text(l.testNotification),
            onTap: () => ref.read(notificationServiceProvider).schedule(PlannedAlert(
                  key: 'test-${DateTime.now().millisecondsSinceEpoch}',
                  at: DateTime.now().add(const Duration(seconds: 5)),
                  title: l.appTitle,
                  body: l.testNotification,
                  sound: AlarmSound.chime,
                )),
          ),
          _header(context, l.backup),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l.exportBackup),
            onTap: () => exportBackup(ref),
          ),
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: Text(l.importBackup),
            onTap: () => importBackup(context, ref),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: Text(l.resetDemo),
            onTap: () => seedWorkspace(ref, context.lang),
          ),
          ListTile(
            leading: Icon(Icons.delete_sweep_outlined, color: Theme.of(context).colorScheme.error),
            title: Text(l.clearAllData),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text(l.clearAllData),
                  content: Text(l.clearAllDataBody),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
                    FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.clearAllData)),
                  ],
                ),
              );
              if (ok == true) clearWorkspace(ref);
            },
          ),
          AboutListTile(
            icon: const Icon(Icons.info_outline),
            applicationName: l.appTitle,
            applicationVersion: '1.0.0',
            applicationLegalese: l.appTagline,
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}

/// Deletes every event, task, goal, habit, shared calendar and journal entry
/// (as tombstones, so the deletion syncs to the user's other devices).
void clearWorkspace(WidgetRef ref) {
  ref.read(eventsProvider.notifier).upsertAll([for (final e in ref.read(eventsProvider)) e.copyWith(deleted: true)]);
  ref.read(tasksProvider.notifier).upsertAll([for (final t in ref.read(tasksProvider)) t.copyWith(deleted: true)]);
  ref.read(goalsProvider.notifier).upsertAll([for (final g in ref.read(goalsProvider)) g.copyWith(deleted: true)]);
  ref.read(habitsProvider.notifier).upsertAll([for (final h in ref.read(habitsProvider)) h.copyWith(deleted: true)]);
  ref.read(calendarsProvider.notifier).upsertAll([for (final c in ref.read(calendarsProvider)) c.copyWith(deleted: true)]);
  ref.read(journalProvider.notifier).upsertAll([for (final j in ref.read(journalProvider)) j.copyWith(deleted: true)]);
}

/// Replaces local data with the persona's sample workspace.
void seedWorkspace(WidgetRef ref, String lang) {
  final now = ref.read(clockProvider)();
  final seed = DemoSeeder(lang, now).build(ref.read(settingsProvider).role);
  final events = ref.read(eventsProvider.notifier);
  final tasks = ref.read(tasksProvider.notifier);
  final goals = ref.read(goalsProvider.notifier);
  final habits = ref.read(habitsProvider.notifier);
  final cals = ref.read(calendarsProvider.notifier);
  final journal = ref.read(journalProvider.notifier);
  events.upsertAll([for (final e in ref.read(eventsProvider)) e.copyWith(deleted: true), ...seed.events]);
  tasks.upsertAll([for (final t in ref.read(tasksProvider)) t.copyWith(deleted: true), ...seed.tasks]);
  goals.upsertAll([for (final g in ref.read(goalsProvider)) g.copyWith(deleted: true), ...seed.goals]);
  habits.upsertAll([for (final h in ref.read(habitsProvider)) h.copyWith(deleted: true), ...seed.habits]);
  cals.upsertAll([for (final c in ref.read(calendarsProvider)) c.copyWith(deleted: true), ...seed.calendars]);
  journal.upsertAll([for (final j in ref.read(journalProvider)) j.copyWith(deleted: true), ...seed.journal]);
}
