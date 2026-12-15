import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter ships `WidgetsLocalizationUg` with `TextDirection.ltr`, but Uyghur
/// is written right-to-left in Arabic script. This delegate is registered
/// *before* `GlobalWidgetsLocalizations.delegate`, so for `ug` the whole
/// widget tree gets `TextDirection.rtl`: navigation, drawers, timelines,
/// `Dismissible` swipe directions and directional icons all mirror.
class UyghurRtlWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const UyghurRtlWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ug';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(const _UgRtlWidgetsLocalizations());

  @override
  bool shouldReload(UyghurRtlWidgetsDelegate old) => false;
}

class _UgRtlWidgetsLocalizations extends WidgetsLocalizationUg {
  const _UgRtlWidgetsLocalizations();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

/// RTL languages the app supports (extend if you add Arabic/Persian/Urdu).
const rtlLanguages = {'ug', 'ar', 'fa', 'ur', 'he'};

bool isRtlLanguage(String code) => rtlLanguages.contains(code);
