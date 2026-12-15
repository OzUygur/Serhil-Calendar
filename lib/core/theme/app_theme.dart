import 'package:material_ui/material_ui.dart';

import '../../data/models/calendar_event.dart';

/// Brand palette sampled from the 2027 calendar logo (crescent + cap + check):
/// navy numerals, light-blue crescent, aqua cap band, green check mark.
abstract final class Brand {
  static const navy = Color(0xFF39518F); // "2027" numerals, cap top
  static const sky = Color(0xFF9ACFFE); // crescent (light blue)
  static const aqua = Color(0xFF60A4CE); // cap band
  static const skyDeep = aqua; // legacy alias
  static const lime = Color(0xFF8CD11C); // check mark (green)
  static const limeDeep = Color(0xFF5E9A0A); // green dark enough for text/icons on white
  static const weekend = Color(0xFFD9686B);
  static const paper = Color(0xFFF1F7FF); // page background (#EBF4FF in print)

  /// Soft header wash like the calendar's corner arcs.
  static const headerGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFFE3F1FF), Color(0xFFF6FBFF), Color(0xFFEFF9E3)],
  );

  /// Brand progress gradient: aqua → green (used for daily progress).
  static const progressGradient = LinearGradient(colors: [aqua, lime]);
}

/// Fonts. Uyghur uses an Arabic-script face; drop `UKIJTuz.ttf` into
/// `assets/fonts/` and register it in pubspec to prefer UKIJ Tuz.
abstract final class AppFonts {
  static const uyghur = 'NotoNaskhArabic';
  static const uyghurFallback = ['UKIJ Tuz', 'NotoNaskhArabic'];
}

/// Categorical colours (fixed order = EventCategory order), validated for
/// colour-vision deficiency separation; separate steps for light & dark.
abstract final class CategoryColors {
  static const _light = [
    Color(0xFF257DE0), // work – blue
    Color(0xFFF47230), // study – orange
    Color(0xFF00B894), // family – aqua
    Color(0xFFF2A600), // health – yellow
    Color(0xFFEE7FAC), // rest – magenta
    Color(0xFF008A17), // personal – green
  ];
  static const _dark = [
    Color(0xFF338CED),
    Color(0xFFE76624),
    Color(0xFF00A888),
    Color(0xFFD28E05),
    Color(0xFFE24D8B),
    Color(0xFF0AAC23),
  ];

  static Color of(EventCategory c, Brightness b) => (b == Brightness.dark ? _dark : _light)[c.index];
  static Color byIndex(int i, Brightness b) => (b == Brightness.dark ? _dark : _light)[i % 6];
}

extension CategoryColorX on BuildContext {
  Color categoryColor(EventCategory c) => CategoryColors.of(c, Theme.of(this).brightness);
}

class AppTheme {
  static TextTheme _text(TextTheme base, bool uyghur) {
    if (!uyghur) return base;
    // Naskh glyphs need more vertical room than Latin.
    return base.apply(fontFamily: AppFonts.uyghur, fontFamilyFallback: AppFonts.uyghurFallback).copyWith(
          bodyLarge: base.bodyLarge?.copyWith(height: 1.5, fontFamily: AppFonts.uyghur),
          bodyMedium: base.bodyMedium?.copyWith(height: 1.5, fontFamily: AppFonts.uyghur),
          bodySmall: base.bodySmall?.copyWith(height: 1.45, fontFamily: AppFonts.uyghur),
        );
  }

  static ThemeData light({required bool uyghur}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.navy,
      primary: Brand.navy,
      secondary: Brand.aqua,
      tertiary: Brand.limeDeep,
      surface: Colors.white,
      brightness: Brightness.light,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: Brand.paper);
    return base.copyWith(
      textTheme: _text(base.textTheme, uyghur),
      appBarTheme: const AppBarTheme(backgroundColor: Brand.paper, surfaceTintColor: Colors.transparent, centerTitle: false),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Brand.sky.withValues(alpha: 0.45)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Brand.sky.withValues(alpha: 0.55),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontFamily: uyghur ? AppFonts.uyghur : null)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Brand.navy, foregroundColor: Colors.white),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      dividerTheme: DividerThemeData(color: Brand.sky.withValues(alpha: 0.4), space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Brand.paper,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  /// High-contrast OLED dark: true-black background saves power on OLED
  /// panels; elevated surfaces step up just enough to stay distinguishable.
  static ThemeData oledDark({required bool uyghur}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.navy,
      brightness: Brightness.dark,
      primary: const Color(0xFFA9D4FF),
      secondary: const Color(0xFF7FBCE3),
      tertiary: const Color(0xFFA6DB5C),
      surface: Colors.black,
      onSurface: const Color(0xFFF2F4F8),
    ).copyWith(
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0A0A0B),
      surfaceContainer: const Color(0xFF111214),
      surfaceContainerHigh: const Color(0xFF17181B),
      surfaceContainerHighest: const Color(0xFF1E2024),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: Colors.black);
    return base.copyWith(
      textTheme: _text(base.textTheme, uyghur),
      appBarTheme: const AppBarTheme(backgroundColor: Colors.black, surfaceTintColor: Colors.transparent, centerTitle: false),
      cardTheme: CardThemeData(
        color: const Color(0xFF0E0F11),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF26292F)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.black,
        indicatorColor: const Color(0xFF243A63),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontFamily: uyghur ? AppFonts.uyghur : null)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFA9D4FF),
        foregroundColor: Colors.black,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF26292F), space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF111214),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}
