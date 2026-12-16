import 'daily_words.dart';

export 'daily_words.dart';

/// Part of speech of a [DailyWord].
enum WordPos { noun, verb, adj, adv }

/// English word of the day: meaning per app language, synonyms, antonyms and
/// an example sentence with its translation.
class DailyWord {
  const DailyWord({
    required this.word,
    required this.pos,
    required this.meaning,
    required this.synonyms,
    required this.antonyms,
    required this.example,
    required this.exampleMeaning,
  });

  final String word;
  final WordPos pos;
  final Map<String, String> meaning;
  final List<String> synonyms;
  final List<String> antonyms;
  final String example;

  /// Translation of [example]; none for English.
  final Map<String, String> exampleMeaning;

  String meaningIn(String lang) => meaning[lang] ?? meaning['en']!;
  String? exampleIn(String lang) => lang == 'en' ? null : exampleMeaning[lang];
}

/// The word for [day]: rotates once per day, [offset] pages on.
DailyWord wordFor(DateTime day, {int offset = 0}) {
  final dayOfYear = day.difference(DateTime(day.year)).inDays;
  return dailyWords[(dayOfYear + offset) % dailyWords.length];
}
