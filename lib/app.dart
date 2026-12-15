import 'dart:ui' show PlatformDispatcher;

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/uyghur_localizations.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/providers.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/background_jobs.dart';
import 'features/shell/home_shell.dart';
import 'features/splash/app_splash.dart';
import 'l10n/app_localizations.dart';

/// Resolves the language actually in use (explicit choice or device).
String effectiveLanguage(String? chosen) {
  if (chosen != null) return chosen;
  final device = PlatformDispatcher.instance.locale.languageCode;
  return AppLocalizations.supportedLocales.any((l) => l.languageCode == device) ? device : 'en';
}

class KalindarApp extends ConsumerWidget {
  const KalindarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final lang = effectiveLanguage(settings.languageCode);
    final uyghur = lang == 'ug';

    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // Must come before GlobalWidgetsLocalizations: forces RTL for Uyghur.
        UyghurRtlWidgetsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: settings.themeMode,
      theme: AppTheme.light(uyghur: uyghur),
      darkTheme: AppTheme.oledDark(uyghur: uyghur),
      themeAnimationDuration: const Duration(milliseconds: 250),
      builder: (context, child) => AppSplash(child: child ?? const SizedBox.shrink()),
      home: settings.onboarded ? const BackgroundJobs(child: HomeShell()) : const OnboardingScreen(),
    );
  }
}
