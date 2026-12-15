import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Locale-aware date/time strings.
///
/// `intl` has no Uyghur date symbols, so Uyghur is formatted by hand using the
/// traditional month names printed on the 2027 Uyghur calendar
/// (قەھرىتان، ھۇت، نەۋرۇز …) and the weekday abbreviations دۈ سە چا پە جۈ شە يە.
class DateText {
  const DateText(this.lang);

  factory DateText.of(BuildContext context) => DateText(Localizations.localeOf(context).languageCode);

  final String lang;

  static const ugMonths = ['قەھرىتان', 'ھۇت', 'نەۋرۇز', 'ئۈمىد', 'باھار', 'سەپەر', 'چىللە', 'تومۇز', 'مىزان', 'ئوغۇز', 'ئوغلاق', 'كۆنەك'];
  static const ugWeekdays = ['دۈشەنبە', 'سەيشەنبە', 'چارشەنبە', 'پەيشەنبە', 'جۈمە', 'شەنبە', 'يەكشەنبە'];
  static const ugWeekdaysShort = ['دۈ', 'سە', 'چا', 'پە', 'جۈ', 'شە', 'يە'];

  bool get _ug => lang == 'ug';
  String get _intlLocale => lang == 'tr' ? 'tr' : 'en';

  String monthName(int month) => _ug ? ugMonths[month - 1] : DateFormat.MMMM(_intlLocale).format(DateTime(2027, month));

  String monthShort(int month) => _ug ? ugMonths[month - 1] : DateFormat.MMM(_intlLocale).format(DateTime(2027, month));

  /// Monday-first short weekday names.
  List<String> weekdayShortNames() => _ug
      ? ugWeekdaysShort
      : [for (var i = 0; i < 7; i++) DateFormat.E(_intlLocale).format(DateTime(2027, 1, 4 + i))];

  String weekdayShort(DateTime d) => weekdayShortNames()[d.weekday - 1];
  String weekday(DateTime d) => _ug ? ugWeekdays[d.weekday - 1] : DateFormat.EEEE(_intlLocale).format(d);

  /// "قەھرىتان 2027" / "January 2027" / "Ocak 2027"
  String monthYear(DateTime d) => _ug ? '${d.year}-يىلى ${ugMonths[d.month - 1]}' : DateFormat.yMMMM(_intlLocale).format(d);

  /// "15-كۆنەك" / "Dec 15" / "15 Ara"
  String dayMonth(DateTime d) => _ug ? '${d.day}-${ugMonths[d.month - 1]}' : DateFormat.MMMd(_intlLocale).format(d);

  /// "سەيشەنبە، 15-كۆنەك" / "Tuesday, Dec 15"
  String weekdayDayMonth(DateTime d) => _ug ? '${weekday(d)}، ${dayMonth(d)}' : DateFormat.MMMEd(_intlLocale).format(d);

  String fullDate(DateTime d) =>
      _ug ? '${d.year}-يىلى ${d.day}-${ugMonths[d.month - 1]}، ${weekday(d)}' : DateFormat.yMMMMEEEEd(_intlLocale).format(d);

  /// 24-hour for Uyghur and Turkish, 12-hour for English.
  String time(DateTime d) => lang == 'en' ? DateFormat.jm('en').format(d) : DateFormat.Hm('tr').format(d);

  String timeRange(DateTime a, DateTime b) => '${time(a)} – ${time(b)}';

  String hourLabel(int hour) => lang == 'en'
      ? DateFormat.j('en').format(DateTime(2027, 1, 1, hour))
      : '${hour.toString().padLeft(2, '0')}:00';
}
