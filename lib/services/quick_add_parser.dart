import '../data/models/calendar_event.dart';
import '../data/models/recurrence.dart';

/// Result of parsing a natural-language quick-add sentence.
class QuickAddResult {
  QuickAddResult({
    required this.title,
    required this.language,
    this.date,
    this.hour,
    this.minute = 0,
    this.durationMinutes,
    this.category = EventCategory.personal,
    this.kind = ReminderKind.general,
    this.recurrence,
    this.categoryDetected = false,
  });

  final String title;

  /// Detected language: `en`, `tr` or `ug`.
  final String language;

  /// Calendar day (time stripped). `null` = no date mentioned.
  final DateTime? date;
  final int? hour;
  final int minute;
  final int? durationMinutes;
  final EventCategory category;
  final ReminderKind kind;
  final RecurrenceRule? recurrence;
  final bool categoryDetected;

  bool get hasTime => hour != null;
  bool get hasDate => date != null;

  /// Birthdays are all-day; a date with no time is all-day as well.
  bool get allDay => kind == ReminderKind.birthday || (date != null && hour == null);

  DateTime? get start {
    if (date == null && hour == null) return null;
    final d = date!;
    return allDay ? DateTime(d.year, d.month, d.day) : DateTime(d.year, d.month, d.day, hour!, minute);
  }

  DateTime? get end {
    final s = start;
    if (s == null) return null;
    if (allDay) return DateTime(s.year, s.month, s.day + 1);
    return s.add(Duration(minutes: durationMinutes ?? defaultDurationFor(kind)));
  }

  static int defaultDurationFor(ReminderKind kind) => switch (kind) {
        ReminderKind.medication => 15,
        ReminderKind.bill => 15,
        ReminderKind.classPeriod => 45,
        ReminderKind.exam => 120,
        _ => 60,
      };
}

/// Rule-based natural-language parser for English, Turkish and Uyghur.
///
/// "I am going to the doctor tomorrow at 3 PM"
/// "Yarın saat 15'te doktora gideceğim"
/// "ئەتە سائەت 3 تە دوختۇرغا بارىمەن"
///
/// Recognised spans (dates, times, durations, recurrence) are cut out of the
/// sentence; what remains becomes the title. Keywords (doctor, exam, …) set
/// the category but stay in the title.
class QuickAddParser {
  const QuickAddParser();

  // Word boundaries that also work for Arabic script (\b does not).
  static const _b = r'(?<=^|[\s,.;:!?،؛(])';
  static const _e = r'(?=$|[\s,.;:!?،؛)])';
  static const _num = r'(\d{1,2})';

  static final _arabicScript = RegExp(r'[؀-ۿ]');
  static final _turkishHints = RegExp(r"[ğşıçİĞŞ]|\b(yarın|bugün|saat|akşam|sabah|toplantı|her gün)\b", caseSensitive: false);

  // ---- vocabulary -----------------------------------------------------------
  static const _enWeekdays = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
  static const _trWeekdays = ['pazartesi', 'salı', 'çarşamba', 'perşembe', 'cuma', 'cumartesi', 'pazar'];
  static const _ugWeekdays = ['دۈشەنبە', 'سەيشەنبە', 'چارشەنبە', 'پەيشەنبە', 'جۈمە', 'شەنبە', 'يەكشەنبە'];

  static const _enMonths = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  static const _trMonths = ['ocak', 'şubat', 'mart', 'nisan', 'mayıs', 'haziran', 'temmuz', 'ağustos', 'eylül', 'ekim', 'kasım', 'aralık'];

  /// Traditional Uyghur month names (as printed on the 2027 Uyghur calendar)
  /// and the international ones; both are accepted.
  static const ugMonthsTraditional = ['قەھرىتان', 'ھۇت', 'نەۋرۇز', 'ئۈمىد', 'باھار', 'سەپەر', 'چىللە', 'تومۇز', 'مىزان', 'ئوغۇز', 'ئوغلاق', 'كۆنەك'];
  static const ugMonthsInternational = ['يانۋار', 'فېۋرال', 'مارت', 'ئاپرېل', 'ماي', 'ئىيۇن', 'ئىيۇل', 'ئاۋغۇست', 'سېنتەبىر', 'ئۆكتەبىر', 'نويابىر', 'دېكابىر'];

  static const _categoryKeywords = <EventCategory, List<String>>{
    EventCategory.health: [
      'doctor', 'dentist', 'hospital', 'clinic', 'medicine', 'pill', 'gym', 'workout', 'physio', 'checkup',
      'doktor', 'diş', 'hastane', 'ilaç', 'spor', 'muayene',
      'دوختۇر', 'دوختۇرخانا', 'دورا', 'چىش', 'مەشىق', 'تەنھەرىكەت', 'دوكتۇر',
    ],
    EventCategory.work: [
      'meeting', 'call', 'client', 'office', 'report', 'deadline', 'project', 'presentation', 'shift', 'standup',
      'toplantı', 'iş', 'rapor', 'proje', 'müşteri', 'sunum', 'vardiya',
      'يىغىن', 'خىزمەت', 'دوكلات', 'ئىشخانا', 'خېرىدار', 'پروجېكت', 'نۆۋەت',
    ],
    EventCategory.study: [
      'exam', 'homework', 'assignment', 'study', 'class', 'lecture', 'lesson', 'quiz', 'thesis', 'grading',
      'sınav', 'ödev', 'ders', 'çalış', 'tez', 'kurs',
      'ئىمتىھان', 'تاپشۇرۇق', 'دەرس', 'ئۆگىنىش', 'لېكسىيە', 'تەييارلىق', 'كۇرس',
    ],
    EventCategory.family: [
      'mom', 'dad', 'family', 'kids', 'wedding', 'birthday', 'parents', 'grandma',
      'anne', 'baba', 'aile', 'düğün', 'doğum günü', 'çocuk',
      'ئائىلە', 'ئانا', 'ئاپا', 'دادا', 'بالا', 'توي', 'تۇغۇلغان كۈن', 'ئاتا-ئانا',
    ],
    EventCategory.rest: [
      'vacation', 'holiday', 'nap', 'movie', 'relax', 'trip',
      'tatil', 'dinlen', 'film', 'gezi',
      'دەم ئېلىش', 'ئارام', 'ساياھەت', 'كىنو',
    ],
  };

  static const _kindKeywords = <ReminderKind, List<String>>{
    ReminderKind.meeting: ['meeting', 'standup', 'toplantı', 'görüşme', 'يىغىن', 'كۆرۈشۈش'],
    ReminderKind.medication: ['pill', 'medicine', 'medication', 'ilaç', 'دورا'],
    ReminderKind.birthday: ['birthday', 'doğum günü', 'تۇغۇلغان كۈن'],
    ReminderKind.bill: ['bill', 'rent', 'payment', 'pay ', 'fatura', 'kira', 'ödeme', 'تۆلەم', 'ئىجارە', 'ھەققى'],
    ReminderKind.exam: ['exam', 'quiz', 'sınav', 'ئىمتىھان'],
    ReminderKind.classPeriod: ['lecture', 'class ', 'ders', 'دەرس'],
  };

  static String detectLanguage(String text) {
    if (_arabicScript.hasMatch(text)) return 'ug';
    if (_turkishHints.hasMatch(text)) return 'tr';
    return 'en';
  }

  QuickAddResult parse(String input, {required DateTime now}) {
    final s = _Scanner(input);
    final lang = detectLanguage(input);
    final today = DateTime(now.year, now.month, now.day);

    RecurrenceRule? recurrence;
    DateTime? date;
    int? hour;
    var minute = 0;
    int? duration;
    String? dayPart; // 'am' | 'pm' | 'evening'

    // ---- recurrence -----------------------------------------------------------
    int? weekdayIn(String text, List<String> names) {
      // Longest name first so "cumartesi" wins over "cuma", "pazartesi" over "pazar".
      for (final i in _byLength(names)) {
        if (text.startsWith(names[i])) return i + 1;
      }
      return null;
    }

    final every = s.take(RegExp('$_b(every|her|ھەر)\\s+(\\S+)(\\s+\\S+)?')) ;
    if (every != null) {
      final word = every.group(2)!;
      final wd = weekdayIn(word, _enWeekdays) ?? weekdayIn(word, _trWeekdays) ?? weekdayIn(word, _ugWeekdays);
      final extra = every.group(3) ?? '';
      if (wd != null) {
        recurrence = RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [wd]);
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else if (word.startsWith('weekday')) {
        recurrence = RecurrenceRule.weekdaysOnly;
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else if (word == 'day' || word == 'gün' || word.startsWith('كۈن')) {
        recurrence = RecurrenceRule.daily;
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else if (word == 'week' || word == 'hafta' || word.startsWith('ھەپتە')) {
        recurrence = RecurrenceRule.weekly;
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else if (word == 'month' || word == 'ay' || word.startsWith('ئاي')) {
        recurrence = RecurrenceRule.monthly;
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else if (word == 'year' || word == 'yıl' || word.startsWith('يىل')) {
        recurrence = RecurrenceRule.yearly;
        s.restoreTail(every, every.start + every.group(0)!.length - extra.length);
      } else {
        s.restore(every);
      }
    }
    if (recurrence == null) {
      if (s.take(RegExp('$_b(daily|everyday)$_e')) != null) recurrence = RecurrenceRule.daily;
      if (s.take(RegExp('${_b}weekly$_e')) != null) recurrence = RecurrenceRule.weekly;
      if (s.take(RegExp('${_b}monthly$_e')) != null) recurrence = RecurrenceRule.monthly;
      if (s.take(RegExp('$_b(yearly|annually)$_e')) != null) recurrence = RecurrenceRule.yearly;
    }

    // ---- relative "in N hours/minutes" ---------------------------------------------
    final inN = s.take(RegExp('${_b}in\\s+(\\d+)\\s*(hours?|hrs?|minutes?|mins?)$_e'));
    if (inN != null) {
      final n = int.parse(inN.group(1)!);
      final t = inN.group(2)!.startsWith('h') ? now.add(Duration(hours: n)) : now.add(Duration(minutes: n));
      date = DateTime(t.year, t.month, t.day);
      hour = t.hour;
      minute = t.minute;
    }

    // ---- relative days ---------------------------------------------------------------
    if (date == null) {
      final rel = <RegExp, int>{
        RegExp('$_b(day after tomorrow|öbür gün|yarından sonra|ئۆگۈنلۈككە|ئۆگۈن)$_e'): 2,
        RegExp('$_b(tomorrow|yarın\\S*|ئەتە\\S*)$_e'): 1,
        RegExp('$_b(today|bugün\\S*|بۈگۈن\\S*)$_e'): 0,
        RegExp('$_b(tonight|bu akşam|بۈگۈن كەچ\\S*)$_e'): 0,
        RegExp('$_b(next week|haftaya|gelecek hafta|كېلەر ھەپتە\\S*)$_e'): 7,
      };
      for (final entry in rel.entries) {
        final m = s.take(entry.key);
        if (m != null) {
          date = today.add(Duration(days: entry.value));
          if (m.group(1)!.contains('night') || m.group(1)!.contains('akşam') || m.group(1)!.contains('كەچ')) {
            dayPart = 'evening';
          }
          break;
        }
      }
    }
    if (date == null) {
      final inDays = s.take(RegExp('$_b(?:in\\s+(\\d+)\\s+days?|(\\d+)\\s+gün\\s+sonra|(\\d+)\\s+كۈندىن\\s+كېيىن)$_e'));
      if (inDays != null) {
        final n = int.parse(inDays.group(1) ?? inDays.group(2) ?? inDays.group(3)!);
        date = today.add(Duration(days: n));
      }
    }

    // ---- explicit dates --------------------------------------------------------------
    date ??= _explicitDate(s, today);

    // ---- weekday names -----------------------------------------------------------
    if (date == null) {
      for (final names in [_enWeekdays, _trWeekdays, _ugWeekdays]) {
        for (final i in _byLength(names)) {
          if (date != null) break;
          final m = s.take(RegExp('$_b(?:on\\s+|next\\s+|this\\s+)?${names[i]}\\S*(?:\\s+(?:günü|كۈنى))?$_e'));
          if (m != null) {
            var diff = (i + 1 - today.weekday) % 7;
            if (diff == 0) diff = 7;
            date = today.add(Duration(days: diff));
          }
        }
        if (date != null) break;
      }
    }

    // ---- day parts -------------------------------------------------------------------
    final partWords = <RegExp, String>{
      RegExp('$_b(in the morning|morning|sabah|ئەتىگەن\\S*|چۈشتىن بۇرۇن)$_e'): 'am',
      RegExp('$_b(in the afternoon|afternoon|öğleden sonra|چۈشتىن كېيىن)$_e'): 'pm',
      RegExp('$_b(in the evening|evening|akşam\\S*|كەچ\\S*|كەچقۇرۇن)$_e'): 'evening',
      RegExp('$_b(at night|gece|كېچە\\S*)$_e'): 'evening',
    };
    for (final e in partWords.entries) {
      if (s.take(e.key) != null) {
        dayPart = e.value;
        break;
      }
    }
    if (s.take(RegExp('$_b(noon|öğlen|öğle|چۈش)$_e')) != null) {
      hour ??= 12;
    }
    if (s.take(RegExp('${_b}midnight$_e')) != null) {
      hour ??= 0;
    }

    // ---- times -------------------------------------------------------------------------
    if (hour == null) {
      // 3:30 pm | 3 pm | at 15:00 | saat 15'te | saat 3:30'da | سائەت 3 تە | 15:00 دە
      final time = s.take(RegExp(
        '$_b(?:at\\s+|saat\\s+|سائەت\\s*)?$_num(?:[:.](\\d{2}))?\\s*(am|pm|a\\.m\\.|p\\.m\\.)?'
        "(?:'?\\s?(?:te|ta|de|da|’te|’da)|\\s?(?:تە|تا|دە|دا|دىن|غىچە))?$_e",
        caseSensitive: false,
      ), where: (m) {
        // Require a time marker so that bare numbers ("buy 2 books") stay in the title.
        final full = m.group(0)!;
        return m.group(2) != null ||
            m.group(3) != null ||
            full.startsWith('at') ||
            full.startsWith('saat') ||
            full.startsWith('سائەت') ||
            RegExp(r"\d\s?('|’)?\s?(te|ta|de|da|تە|تا|دە|دا)$").hasMatch(full);
      });
      if (time != null) {
        hour = int.parse(time.group(1)!);
        minute = int.tryParse(time.group(2) ?? '') ?? 0;
        final ampm = time.group(3)?.toLowerCase().replaceAll('.', '');
        if (ampm == 'pm' && hour < 12) hour += 12;
        if (ampm == 'am' && hour == 12) hour = 0;
        if (ampm == null && hour <= 12) {
          if (dayPart == 'pm' || dayPart == 'evening') {
            if (hour < 12) hour += 12;
          } else if (dayPart != 'am' && hour >= 1 && hour <= 6) {
            // "at 3" for an appointment almost always means 15:00.
            hour += 12;
          }
        }
        if (hour > 23 || minute > 59) {
          hour = null;
          minute = 0;
          s.restore(time);
        }
      }
    }
    if (hour == null && dayPart != null) {
      hour = switch (dayPart) { 'am' => 9, 'pm' => 15, _ => 19 };
    }

    // ---- duration --------------------------------------------------------------------
    final dur = s.take(RegExp(
      '$_b(?:for\\s+)?(\\d+(?:[.,]\\d+)?)\\s*(hours?|hrs?|h|minutes?|mins?|saat(?:lik)?\\s+boyunca|saatlik|dakika(?:lık)?|سائەتلىك|مىنۇتلۇق)$_e',
    ));
    if (dur != null) {
      final n = double.parse(dur.group(1)!.replaceAll(',', '.'));
      final unit = dur.group(2)!;
      final isHours = unit.startsWith('h') || unit.startsWith('saat') || unit.startsWith('سائەت');
      duration = (isHours ? n * 60 : n).round();
    }

    // A time without a date means today (or tomorrow if that time has passed).
    if (date == null && hour != null) {
      final candidate = DateTime(today.year, today.month, today.day, hour, minute);
      date = candidate.isBefore(now) ? today.add(const Duration(days: 1)) : today;
    }
    if (date == null && recurrence != null) date = today;

    // ---- category / kind (keywords stay in the title) ---------------------------
    final lowered = s.lowered;
    EventCategory? category;
    for (final e in _categoryKeywords.entries) {
      if (e.value.any((k) => _hasWord(lowered, k))) {
        category = e.key;
        break;
      }
    }
    var kind = ReminderKind.general;
    for (final e in _kindKeywords.entries) {
      if (e.value.any((k) => _hasWord(lowered, k.trim()))) {
        kind = e.key;
        break;
      }
    }
    if (kind == ReminderKind.birthday) recurrence ??= RecurrenceRule.yearly;

    return QuickAddResult(
      title: _cleanTitle(s.remaining, lang),
      language: lang,
      date: date,
      hour: hour,
      minute: minute,
      durationMinutes: duration,
      category: category ?? EventCategory.personal,
      categoryDetected: category != null,
      kind: kind,
      recurrence: recurrence,
    );
  }

  static List<int> _byLength(List<String> names) =>
      List.generate(names.length, (i) => i)..sort((a, b) => names[b].length.compareTo(names[a].length));

  static bool _hasWord(String text, String stem) =>
      RegExp('(?:^|[\\s,.;:!?،\'’])${RegExp.escape(stem)}').hasMatch(text);

  DateTime? _explicitDate(_Scanner s, DateTime today) {
    DateTime fix(int y, int m, int d, bool explicitYear) {
      var r = DateTime(y, m, d);
      if (!explicitYear && r.isBefore(today)) r = DateTime(y + 1, m, d);
      return r;
    }

    bool valid(int m, int d) => m >= 1 && m <= 12 && d >= 1 && d <= 31;

    // ISO 2027-03-21
    final iso = s.take(RegExp(r'(?<=^|\s)(\d{4})-(\d{1,2})-(\d{1,2})(?=$|\s|[,.])'));
    if (iso != null) {
      return DateTime(int.parse(iso.group(1)!), int.parse(iso.group(2)!), int.parse(iso.group(3)!));
    }
    // 21.03(.2027) or 21/03(/2027) – day first (Turkish/Uyghur/European).
    final dmy = s.take(RegExp(r'(?<=^|\s)(\d{1,2})[./](\d{1,2})(?:[./](\d{2,4}))?(?=$|\s|[,]|[\x27’]?\S{0,3}\s)'));
    if (dmy != null) {
      final d = int.parse(dmy.group(1)!), m = int.parse(dmy.group(2)!);
      if (valid(m, d)) {
        final y = dmy.group(3) == null ? today.year : int.parse(dmy.group(3)!) + (dmy.group(3)!.length == 2 ? 2000 : 0);
        return fix(y, m, d, dmy.group(3) != null);
      }
      s.restore(dmy);
    }
    // "dec 25", "december 25th", "25 dec", "25 aralık", "25-دېكابىر", "قەھرىتاننىڭ 5"
    final monthLists = <List<String>>[_enMonths, _trMonths, ugMonthsTraditional, ugMonthsInternational];
    for (final list in monthLists) {
      for (var i = 0; i < 12; i++) {
        final name = RegExp.escape(list[i]);
        final dayFirst = s.take(RegExp('$_b(?:on\\s+)?(\\d{1,2})(?:st|nd|rd|th|-|\\.)?\\s*$name\\S*$_e'));
        final m = dayFirst ?? s.take(RegExp('$_b(?:on\\s+)?$name\\S*\\s+(\\d{1,2})(?:st|nd|rd|th|-|\\.)?(?:\\s*\\S*كۈنى)?$_e'));
        if (m != null) {
          final d = int.parse(m.group(1)!);
          if (valid(i + 1, d)) return fix(today.year, i + 1, d, false);
          s.restore(m);
        }
      }
    }
    return null;
  }

  static final _fillers = <String, List<String>>{
    'en': ["i am", "i'm", "im", "i have to", "i have a", "i have an", "i have", "i need to", "i will", "i'll", "remind me to", "remind me", "don't forget to", "need to", "go to the", "add"],
    'tr': ['hatırlat', 'bana', 'lütfen'],
    'ug': ['ئەسكەرتىپ قوي', 'ئېسىمگە سال'],
  };

  static final _danglers = RegExp(
    r"^(?:at|on|in|for|by|the|and|to|saat|da|de|te|ta|ve|تە|دە|دا|تا|ۋە)\s+|\s+(?:at|on|in|for|by|and|from|saat|da|de|te|ta|ve|تە|دە|دا|تا|ۋە)$",
    caseSensitive: false,
  );

  String _cleanTitle(String text, String lang) {
    var t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    t = t.replaceAll(RegExp(r"^[\s,.;:'’-]+|[\s,.;:'’-]+$"), '');
    final lower = t.toLowerCase();
    for (final f in _fillers[lang] ?? const <String>[]) {
      if (lower.startsWith('$f ')) {
        t = t.substring(f.length).trim();
        break;
      }
    }
    String prev;
    do {
      prev = t;
      t = t.replaceAll(_danglers, '').trim();
      t = t.replaceAll(RegExp(r"^[\s,.;:'’-]+|[\s,.;:'’-]+$"), '');
    } while (t != prev);
    if (t.isEmpty) return t;
    // Capitalise the first letter for Latin scripts.
    return t[0].toUpperCase() + t.substring(1);
  }
}

/// Mutable view of the sentence: matched spans are blanked out so the rest
/// can become the title. Matching runs on a lower-cased copy that has exactly
/// the same length as the original (Turkish "İ" would otherwise grow).
class _Scanner {
  _Scanner(String input)
      : _original = input.split(''),
        _lowered = input.split('').map((c) {
          if (c == 'İ') return 'i';
          if (c == 'I') return 'i';
          final l = c.toLowerCase();
          return l.length == 1 ? l : c;
        }).toList();

  final List<String> _original;
  final List<String> _lowered;
  final Map<RegExpMatch, List<String>> _backup = {};

  String get lowered => _lowered.join();
  String get remaining => _original.join();

  RegExpMatch? take(RegExp re, {bool Function(RegExpMatch m)? where}) {
    final text = lowered;
    final pattern = RegExp(re.pattern, caseSensitive: false, unicode: true);
    for (final m in pattern.allMatches(text)) {
      if (m.group(0)!.trim().isEmpty) continue;
      if (where != null && !where(m)) continue;
      _backup[m] = [
        _original.sublist(m.start, m.end).join(),
        _lowered.sublist(m.start, m.end).join(),
      ];
      for (var i = m.start; i < m.end; i++) {
        _original[i] = ' ';
        _lowered[i] = ' ';
      }
      return m;
    }
    return null;
  }

  /// Undo a [take].
  void restore(RegExpMatch m) => restoreTail(m, m.start);

  /// Undo the part of a [take] from [from] to the end of the match.
  void restoreTail(RegExpMatch m, int from) {
    final saved = _backup[m];
    if (saved == null) return;
    for (var i = from; i < m.end; i++) {
      _original[i] = saved[0][i - m.start];
      _lowered[i] = saved[1][i - m.start];
    }
  }
}
