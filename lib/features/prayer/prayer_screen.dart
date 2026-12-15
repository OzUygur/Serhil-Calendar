import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/providers.dart';
import '../../services/hijri_service.dart';
import '../../services/prayer_service.dart';

/// Today's prayer times (ناماز ۋاقىتلىرى), Hijri date, Qibla and upcoming
/// Islamic holidays.
class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final s = ref.watch(settingsProvider);
    final now = ref.watch(clockProvider)();
    final service = ref.watch(prayerServiceProvider);
    final times = service.timesFor(date: now, latitude: s.homeLatitude, longitude: s.homeLongitude, method: s.prayerMethod, hanafi: s.hanafi);
    final next = service.nextPrayer(now: now, latitude: s.homeLatitude, longitude: s.homeLongitude, method: s.prayerMethod, hanafi: s.hanafi);
    final hijri = ref.watch(hijriServiceProvider);
    final holidays = ref
        .watch(holidayServiceProvider)
        .holidaysFor(now.year, {HolidayRegion.islamic})
        .followedBy(ref.watch(holidayServiceProvider).holidaysFor(now.year + 1, {HolidayRegion.islamic}))
        .where((h) => !h.date.isBefore(DateTime(now.year, now.month, now.day)))
        .take(5);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.prayerTimes)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Brand.navy,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(hijri.format(now, context.lang), style: const TextStyle(color: Brand.sky, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(l.nextPrayer(l.prayerLabel(next.name), dt.time(next.time)),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${s.homeName} · ${l.qibla(service.qibla(s.homeLatitude, s.homeLongitude).round())}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              for (final p in times)
                ListTile(
                  leading: Icon(
                    p.name == PrayerName.sunrise ? Icons.wb_twilight : Icons.mosque_outlined,
                    color: p.name == next.name ? Brand.lime : scheme.onSurfaceVariant,
                  ),
                  title: Text(l.prayerLabel(p.name), style: TextStyle(fontWeight: p.name == next.name ? FontWeight.w800 : FontWeight.w500)),
                  trailing: Text(dt.time(p.time), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: Text(l.adhanReminders),
                value: s.adhanReminders,
                onChanged: (v) async {
                  if (v) await ref.read(notificationServiceProvider).requestPermissions();
                  ref.read(settingsProvider.notifier).update((x) => x.copyWith(adhanReminders: v));
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.schedule),
                title: Text(l.asrHanafi),
                value: s.hanafi,
                onChanged: (v) => ref.read(settingsProvider.notifier).update((x) => x.copyWith(hanafi: v)),
              ),
              ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: Text(l.calculationMethod),
                trailing: DropdownButton<PrayerMethod>(
                  value: s.prayerMethod,
                  underline: const SizedBox.shrink(),
                  items: [for (final m in PrayerMethod.values) DropdownMenuItem(value: m, child: Text(m.name))],
                  onChanged: (m) => ref.read(settingsProvider.notifier).update((x) => x.copyWith(prayerMethod: m)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Text(l.holidays, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final h in holidays)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.star_rounded, color: Brand.weekend),
              title: Text(l.holidayLabel(h.id)),
              subtitle: Text('${dt.fullDate(h.date)} · ${hijri.format(h.date, context.lang)}'),
            ),
        ],
      ),
    );
  }
}

/// Compact "next prayer" chip for the Today dashboard.
class NextPrayerChip extends ConsumerWidget {
  const NextPrayerChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final now = ref.watch(clockProvider)();
    final next = ref.watch(prayerServiceProvider).nextPrayer(
          now: now,
          latitude: s.homeLatitude,
          longitude: s.homeLongitude,
          method: s.prayerMethod,
          hanafi: s.hanafi,
        );
    final l = context.l10n;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ActionChip(
        avatar: const Icon(Icons.mosque_outlined, size: 18),
        label: Text(l.nextPrayer(l.prayerLabel(next.name), DateText.of(context).time(next.time))),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrayerScreen())),
      ),
    );
  }
}
