import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/l10n/labels.dart';
import '../../services/install/install_service.dart';

/// True when the web app can still be installed on this device (or an APK is offered).
bool canOfferInstall(WidgetRef ref) =>
    kIsWeb && (ref.watch(installModeProvider) != InstallMode.installed || ref.watch(apkUrlProvider).value != null);

/// "Install the app" button for app bars: shown on the web only, until installed.
class InstallAppButton extends ConsumerWidget {
  const InstallAppButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!canOfferInstall(ref)) return const SizedBox.shrink();
    return IconButton(
      tooltip: context.l10n.installApp,
      icon: const Icon(Icons.install_mobile_rounded),
      onPressed: () => showInstallSheet(context),
    );
  }
}

Future<void> showInstallSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _InstallSheet(),
    );

class _InstallSheet extends ConsumerWidget {
  const _InstallSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final mode = ref.watch(installModeProvider);
    final apk = ref.watch(apkUrlProvider).value;

    Widget step(int n, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: Brand.aqua.withValues(alpha: 0.18),
              child: Text('$n', style: const TextStyle(fontWeight: FontWeight.w800, color: Brand.navy, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
          ]),
        );

    final body = switch (mode) {
      InstallMode.installed => [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.check_circle_rounded, color: Brand.limeDeep),
            title: Text(l.installDone),
          ),
        ],
      InstallMode.prompt => [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.install_mobile_rounded),
              label: Text(l.installNow),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () async {
                final ok = await ref.read(installModeProvider.notifier).install();
                if (ok && context.mounted) Navigator.pop(context);
              },
            ),
          ),
        ],
      InstallMode.ios => [step(1, l.installIosStep1), step(2, l.installIosStep2), step(3, l.installIosStep3)],
      InstallMode.manual => [step(1, l.installManual)],
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const BrandLogo(size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.installApp, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                Text(l.appTitle, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          if (mode != InstallMode.installed) ...[
            Text(l.installAppBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
          ],
          ...body,
          if (apk != null && mode != InstallMode.ios) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.android_rounded, color: Brand.limeDeep),
                label: Text(l.downloadApk),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => launchUrl(apk, webOnlyWindowName: '_self'),
              ),
            ),
            const SizedBox(height: 8),
            Text(l.downloadApkHint, style: theme.textTheme.bodySmall),
          ],
        ]),
      ),
    );
  }
}
