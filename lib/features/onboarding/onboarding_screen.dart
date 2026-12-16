import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/l10n/labels.dart';
import '../../core/widgets/common.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/providers.dart';
import '../install/install_sheet.dart';
import '../settings/settings_screen.dart';
import '../today/today_screen.dart';

/// First run: pick a language (the screen re-renders instantly, mirroring
/// for Uyghur) and a persona, then optionally load that persona's sample
/// workspace.
final _withSampleData = NotifierProvider.autoDispose<_Flag, bool>(_Flag.new);

class _Flag extends Notifier<bool> {
  @override
  bool build() => true;
  void toggle(bool v) => state = v;
}

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final current = effectiveLanguage(s.languageCode);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Center(child: BrandLogo(size: 128)),
            const SizedBox(height: 12),
            Text(l.welcome, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary)),
            const SizedBox(height: 8),
            Text(l.welcomeBody, textAlign: TextAlign.center),
            const SizedBox(height: 28),
            Text(l.chooseLanguage, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: current,
                  items: [for (final e in languageNames.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                  onChanged: (v) {
                    if (v == null) return;
                    Haptics.tap();
                    ref.read(settingsProvider.notifier).update((x) => x.copyWith(languageCode: v));
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(l.chooseRole, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final r in UserRole.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  color: r == s.role ? scheme.primaryContainer : null,
                  child: ListTile(
                    leading: Icon(roleIcon(r), color: scheme.primary),
                    title: Text(l.roleLabel(r), style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(l.roleDescription(r)),
                    trailing: r == s.role ? const Icon(Icons.check_circle) : null,
                    onTap: () {
                      Haptics.tap();
                      ref.read(settingsProvider.notifier).update((x) => x.copyWith(role: r));
                    },
                  ),
                ),
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: ref.watch(_withSampleData),
              onChanged: (v) => ref.read(_withSampleData.notifier).toggle(v),
              title: Text(l.startWithSamples),
              subtitle: Text(l.startWithSamplesBody),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              onPressed: () async {
                Haptics.success();
                ref.read(settingsProvider.notifier).update((x) => x.copyWith(languageCode: current));
                if (ref.read(_withSampleData)) seedWorkspace(ref, current);
                await ref.read(notificationServiceProvider).requestPermissions().catchError((_) => false);
                ref.read(settingsProvider.notifier).update((x) => x.copyWith(onboarded: true));
              },
              child: Text(l.getStarted),
            ),
            // Web only: install as an app (hidden once installed).
            if (canOfferInstall(ref)) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.install_mobile_rounded),
                label: Text(l.installApp),
                onPressed: () => showInstallSheet(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
