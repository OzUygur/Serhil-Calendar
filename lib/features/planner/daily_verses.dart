/// Daily Qur'an verses and prophetic supplications shown on the planner.
/// Arabic is shown with full vowel marks; meaning in the UI language.
class DailyVerse {
  const DailyVerse({required this.arabic, required this.title, required this.meaning, required this.source});
  final String arabic;

  /// Short heading, per language code (ug/tr/en).
  final Map<String, String> title;
  final Map<String, String> meaning;
  final Map<String, String> source;

  String titleIn(String lang) => title[lang] ?? title['en']!;
  String meaningIn(String lang) => meaning[lang] ?? meaning['en']!;
  String sourceIn(String lang) => source[lang] ?? source['en']!;
}

/// The verse for [day]: rotates once per day, offset lets the user page on.
DailyVerse verseFor(DateTime day, {int offset = 0}) {
  final dayOfYear = day.difference(DateTime(day.year)).inDays;
  return dailyVerses[(dayOfYear + offset) % dailyVerses.length];
}

const dailyVerses = <DailyVerse>[
  DailyVerse(
    arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    title: {
      'ug': 'دۇنيا ۋە ئاخىرەت ياخشىلىقى دۇئاسى',
      'tr': 'Dünya ve ahiret iyiliği duası',
      'en': 'For good in this world and the next',
    },
    meaning: {
      'ug': '«پەرۋەردىگارىمىز! بىزگە دۇنيادىمۇ ياخشىلىق ئاتا قىلغىن، ئاخىرەتتىمۇ ياخشىلىق ئاتا قىلغىن ۋە بىزنى دوزاخ ئازابىدىن ساقلىغىن.»',
      'tr': '“Rabbimiz! Bize dünyada da iyilik ver, ahirette de iyilik ver ve bizi ateş azabından koru.”',
      'en': '“Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.”',
    },
    source: {'ug': 'سۈرە بەقەرە، 201-ئايەت', 'tr': 'Bakara Suresi, 201', 'en': 'Al-Baqarah 2:201'},
  ),
  DailyVerse(
    arabic: 'رَّبِّ زِدْنِي عِلْمًا',
    title: {'ug': 'ئىلىم ۋە بىلىمنى زىيادە قىلىش دۇئاسى', 'tr': 'İlim artışı için dua', 'en': 'For more knowledge'},
    meaning: {
      'ug': '«پەرۋەردىگارىم! مېنىڭ ئىلمىمنى تېخىمۇ زىيادە قىلغىن.»',
      'tr': '“Rabbim, ilmimi artır.”',
      'en': '“My Lord, increase me in knowledge.”',
    },
    source: {'ug': 'سۈرە تاھا، 114-ئايەت', 'tr': 'Tâhâ Suresi, 114', 'en': 'Ta-Ha 20:114'},
  ),
  DailyVerse(
    arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    title: {'ug': 'ئاللاھقا تايىنىش ۋە تەۋەككۈل ئايىتى', 'tr': 'Tevekkül ayeti', 'en': 'Trust in God'},
    meaning: {
      'ug': '«بىزگە ئاللاھ يېتەرلىكتۇر، ئۇ نېمىدېگەن ياخشى ۋەكىل (ھىمايىچى)!»',
      'tr': '“Allah bize yeter; O ne güzel vekildir.”',
      'en': '“God is sufficient for us, and He is the best Disposer of affairs.”',
    },
    source: {'ug': 'سۈرە ئال ئىمران، 173-ئايەت', 'tr': 'Âl-i İmrân Suresi, 173', 'en': 'Al Imran 3:173'},
  ),
  DailyVerse(
    arabic: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
    title: {'ug': 'ئۈمىد ۋە ئاسانلىق خۇش خەۋىرى', 'tr': 'Zorlukla beraber kolaylık', 'en': 'With hardship comes ease'},
    meaning: {
      'ug': '«شۈبھىسىزكى، قىيىنچىلىق بىلەن بىللە چوقۇم ئاسانلىق باردۇر. ھەقىقەتەن قىيىنچىلىق بىلەن بىللە ئاسانلىق باردۇر.»',
      'tr': '“Şüphesiz zorlukla beraber bir kolaylık vardır. Gerçekten, zorlukla beraber bir kolaylık vardır.”',
      'en': '“Indeed, with hardship comes ease. Indeed, with hardship comes ease.”',
    },
    source: {'ug': 'سۈرە شەرھ، 5–6-ئايەتلەر', 'tr': 'İnşirâh Suresi, 5–6', 'en': 'Ash-Sharh 94:5–6'},
  ),
  DailyVerse(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
    title: {
      'ug': 'پايدىلىق ئىلىم ۋە ھالال رىزىق دۇئاسى',
      'tr': 'Faydalı ilim ve helal rızık duası',
      'en': 'For beneficial knowledge and good provision',
    },
    meaning: {
      'ug': '«ئى ئاللاھ! مەن سەندىن پايدىلىق ئىلىم، پاك-ھالال رىزىق ۋە قوبۇل بولىدىغان ياخشى ئەمەلنى سورايمەن.»',
      'tr': '“Allah’ım! Senden faydalı ilim, helal rızık ve kabul edilmiş amel isterim.”',
      'en': '“O God, I ask You for beneficial knowledge, good provision and deeds that are accepted.”',
    },
    source: {'ug': 'سۈنەن ئىبنى ماجە', 'tr': 'İbn Mâce', 'en': 'Sunan Ibn Majah'},
  ),
  DailyVerse(
    arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي ۝ وَيَسِّرْ لِي أَمْرِي',
    title: {
      'ug': 'كۆڭۈل ئازادىلىكى ۋە ئىشلارنىڭ ئاسانلىقى دۇئاسى',
      'tr': 'Gönül ferahlığı ve kolaylık duası',
      'en': 'For an open heart and an easy task',
    },
    meaning: {
      'ug': '«پەرۋەردىگارىم! مېنىڭ كۆكسۈمنى كەڭ قىلغىن، ئىشىمنى ماڭا ئاسان قىلغىن.»',
      'tr': '“Rabbim! Göğsümü genişlet, işimi bana kolaylaştır.”',
      'en': '“My Lord, expand my chest for me and ease my task for me.”',
    },
    source: {'ug': 'سۈرە تاھا، 25–26-ئايەتلەر', 'tr': 'Tâhâ Suresi, 25–26', 'en': 'Ta-Ha 20:25–26'},
  ),
  DailyVerse(
    arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    title: {'ug': 'سەھەرلىك ئويغىنىش ۋە شۈكۈر دۇئاسى', 'tr': 'Sabah uyanış duası', 'en': 'On waking up'},
    meaning: {
      'ug': '«بىزنى ئۆلتۈرگەندىن (ئۇخلاتقاندىن) كېيىن قايتا تىرىلدۈرگەن (ئويغاتقان) ئاللاھقا ھەمدۇسانالار بولسۇن، قايتىپ بارىدىغان جايمۇ ئۇنىڭ دەرگاھىدۇر.»',
      'tr': '“Bizi öldürdükten (uyuttuktan) sonra dirilten Allah’a hamdolsun; dönüş O’nadır.”',
      'en': '“Praise be to God, who gave us life after causing us to die (sleep), and to Him is the return.”',
    },
    source: {'ug': 'سەھىھۇل بۇخارى', 'tr': 'Buhârî', 'en': 'Sahih al-Bukhari'},
  ),
];
