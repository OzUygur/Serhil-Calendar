/// Daily math formulas and science facts shown next to the verse & dua.
/// [formula] is always laid out left-to-right; text is per language code.
class DailyFact {
  const DailyFact({required this.formula, required this.title, required this.meaning});
  final String formula;
  final Map<String, String> title;
  final Map<String, String> meaning;

  String titleIn(String lang) => title[lang] ?? title['en']!;
  String meaningIn(String lang) => meaning[lang] ?? meaning['en']!;
}

/// The fact for [day] from [list]: rotates once per day, offset pages on.
DailyFact factFor(List<DailyFact> list, DateTime day, {int offset = 0}) {
  final dayOfYear = day.difference(DateTime(day.year)).inDays;
  return list[(dayOfYear + offset) % list.length];
}

const mathFacts = <DailyFact>[
  DailyFact(
    formula: 'a² + b² = c²',
    title: {'ug': 'پىفاگور تېئورېمىسى', 'tr': 'Pisagor teoremi', 'en': 'Pythagorean theorem'},
    meaning: {
      'ug': 'تىك بۇلۇڭلۇق ئۈچبۇلۇڭدا گىپوتېنۇزانىڭ كۋادراتى قالغان ئىككى تەرەپنىڭ كۋادراتلىرىنىڭ يىغىندىسىغا تەڭ.',
      'tr': 'Dik üçgende hipotenüsün karesi, diğer iki kenarın karelerinin toplamına eşittir.',
      'en': 'In a right triangle, the square of the hypotenuse equals the sum of the squares of the other two sides.',
    },
  ),
  DailyFact(
    formula: 'A = π · r²',
    title: {'ug': 'دائىرىنىڭ يۈزى', 'tr': 'Dairenin alanı', 'en': 'Area of a circle'},
    meaning: {
      'ug': 'دائىرىنىڭ يۈزى π نى رادىئۇسنىڭ كۋادراتىغا كۆپەيتكەنگە تەڭ (π ≈ 3.14159).',
      'tr': 'Dairenin alanı, π ile yarıçapın karesinin çarpımıdır (π ≈ 3,14159).',
      'en': 'The area of a circle is π times the radius squared (π ≈ 3.14159).',
    },
  ),
  DailyFact(
    formula: 'x = (−b ± √(b² − 4ac)) / 2a',
    title: {'ug': 'كۋادرات تەڭلىمىنىڭ يىلتىزى', 'tr': 'İkinci dereceden denklemin kökleri', 'en': 'Quadratic formula'},
    meaning: {
      'ug': 'a ≠ 0 بولغاندا ax² + bx + c = 0 تەڭلىمىسىنى يېشىدۇ.',
      'tr': 'a ≠ 0 için ax² + bx + c = 0 denklemini çözer.',
      'en': 'Solves ax² + bx + c = 0 for any a ≠ 0.',
    },
  ),
  DailyFact(
    formula: '(a + b)² = a² + 2ab + b²',
    title: {'ug': 'يىغىندىنىڭ كۋادراتى', 'tr': 'Toplamın karesi', 'en': 'Square of a sum'},
    meaning: {
      'ug': 'كاللىدا ھېسابلاشقا قولايلىق: 21² = 400 + 40 + 1 = 441.',
      'tr': 'Zihinden hesap için pratik: 21² = 400 + 40 + 1 = 441.',
      'en': 'Handy for mental math: 21² = 400 + 40 + 1 = 441.',
    },
  ),
  DailyFact(
    formula: '1 + 2 + … + n = n(n + 1) / 2',
    title: {'ug': 'گاۋس يىغىندىسى', 'tr': 'Gauss toplamı', 'en': "Gauss's sum"},
    meaning: {
      'ug': 'ياش گاۋس 1 دىن 100 گىچە بولغان سانلارنى بىر نەچچە سېكۇنتتا قوشۇپ چىققان: 100 · 101 / 2 = 5050.',
      'tr': "Genç Gauss 1'den 100'e kadar olan sayıları saniyeler içinde topladı: 100 · 101 / 2 = 5050.",
      'en': 'Young Gauss added the numbers from 1 to 100 in seconds: 100 · 101 / 2 = 5050.',
    },
  ),
  DailyFact(
    formula: 'sin²α + cos²α = 1',
    title: {'ug': 'ترىگونومېترىيىنىڭ ئاساسىي فورمۇلاسى', 'tr': 'Temel trigonometri özdeşliği', 'en': 'Basic trigonometric identity'},
    meaning: {
      'ug': 'ھەر قانداق α بۇلۇڭى ئۈچۈن توغرا؛ بۇ بىرلىك چەمبەردىكى پىفاگور تېئورېمىسى.',
      'tr': 'Her α açısı için geçerlidir; birim çemberdeki Pisagor teoremidir.',
      'en': 'True for every angle α — it is Pythagoras on the unit circle.',
    },
  ),
  DailyFact(
    formula: 'α + β + γ = 180°',
    title: {'ug': 'ئۈچبۇلۇڭنىڭ بۇلۇڭلىرى', 'tr': 'Üçgenin iç açıları', 'en': 'Angles of a triangle'},
    meaning: {
      'ug': 'ھەر قانداق ئۈچبۇلۇڭنىڭ ئۈچ ئىچكى بۇلۇڭىنىڭ يىغىندىسى ھەمىشە 180° بولىدۇ.',
      'tr': 'Her üçgenin üç iç açısının toplamı her zaman 180°’dir.',
      'en': 'The three inner angles of any triangle always add up to 180°.',
    },
  ),
];

const scienceFacts = <DailyFact>[
  DailyFact(
    formula: 'F = m · a',
    title: {'ug': 'نيۇتوننىڭ ئىككىنچى قانۇنى', 'tr': "Newton'un ikinci yasası", 'en': "Newton's second law"},
    meaning: {
      'ug': 'كۈچ ماسسا بىلەن تېزلىنىشنىڭ كۆپەيتمىسىگە تەڭ: ئېغىر ھارۋىنى ئىتتىرىش ئۈچۈن تېخىمۇ كۆپ كۈچ كېرەك.',
      'tr': 'Kuvvet, kütle ile ivmenin çarpımıdır: ağır bir arabayı itmek daha çok kuvvet ister.',
      'en': 'Force equals mass times acceleration: pushing a heavier cart takes more force.',
    },
  ),
  DailyFact(
    formula: 'E = m · c²',
    title: {'ug': 'ماسسا ۋە ئېنېرگىيە', 'tr': 'Kütle–enerji eşdeğerliği', 'en': 'Mass–energy equivalence'},
    meaning: {
      'ug': 'ناھايىتى ئاز ماسسىدا غايەت زور ئېنېرگىيە بار؛ c — يورۇقلۇق تېزلىكى.',
      'tr': 'Çok az bir kütle muazzam bir enerji taşır; c ışık hızıdır.',
      'en': 'A tiny amount of mass holds an enormous amount of energy; c is the speed of light.',
    },
  ),
  DailyFact(
    formula: '6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂',
    title: {'ug': 'فوتوسىنتېز', 'tr': 'Fotosentez', 'en': 'Photosynthesis'},
    meaning: {
      'ug': 'ئۆسۈملۈكلەر قۇياش نۇرى ئارقىلىق كاربون دىئوكسىد بىلەن سۇنى شېكەر ۋە ئوكسىگېنغا ئايلاندۇرىدۇ.',
      'tr': 'Bitkiler güneş ışığıyla karbondioksit ve suyu şekere ve oksijene dönüştürür.',
      'en': 'Plants use sunlight to turn carbon dioxide and water into sugar and oxygen.',
    },
  ),
  DailyFact(
    formula: 'c ≈ 300 000 km/s',
    title: {'ug': 'يورۇقلۇق تېزلىكى', 'tr': 'Işık hızı', 'en': 'Speed of light'},
    meaning: {
      'ug': 'قۇياش نۇرى يەرشارىغا تەخمىنەن 8 مىنۇت 20 سېكۇنتتا يېتىپ كېلىدۇ.',
      'tr': "Güneş ışığı Dünya'ya yaklaşık 8 dakika 20 saniyede ulaşır.",
      'en': 'Sunlight takes about 8 minutes 20 seconds to reach Earth.',
    },
  ),
  DailyFact(
    formula: 'H₂O : 0 °C ↔ 100 °C',
    title: {'ug': 'سۇ', 'tr': 'Su', 'en': 'Water'},
    meaning: {
      'ug': 'دېڭىز يۈزى ئېگىزلىكىدە ساپ سۇ 0 °C دا مۇزلاپ، 100 °C دا قاينايدۇ؛ مۇزنىڭ زىچلىقى تۆۋەن بولغاچقا سۇ ئۈستىدە لەيلەيدۇ.',
      'tr': "Deniz seviyesinde saf su 0 °C'de donar, 100 °C'de kaynar; buz daha az yoğun olduğu için suyun üstünde yüzer.",
      'en': 'At sea level pure water freezes at 0 °C and boils at 100 °C; ice floats because it is less dense.',
    },
  ),
  DailyFact(
    formula: 'g ≈ 9.8 m/s²',
    title: {'ug': 'ئېغىرلىق تېزلىنىشى', 'tr': 'Yerçekimi ivmesi', 'en': 'Gravity on Earth'},
    meaning: {
      'ug': 'چۈشۈۋاتقان جىسىم (ھاۋا قارشىلىقى ھېسابقا ئېلىنمىغاندا) ھەر سېكۇنتتا تەخمىنەن 9.8 m/s تېزلىك ئاشۇرىدۇ.',
      'tr': 'Düşen bir cisim (hava direnci yok sayılırsa) her saniye yaklaşık 9,8 m/s hız kazanır.',
      'en': 'A falling object gains about 9.8 m/s of speed every second (ignoring air resistance).',
    },
  ),
  DailyFact(
    formula: 'U = I · R',
    title: {'ug': 'ئوم قانۇنى', 'tr': 'Ohm yasası', 'en': "Ohm's law"},
    meaning: {
      'ug': 'توك بېسىمى توك كۈچى بىلەن قارشىلىقنىڭ كۆپەيتمىسىگە تەڭ — ھەممە توك زەنجىرىنىڭ ئاساسى.',
      'tr': 'Gerilim, akım ile direncin çarpımıdır; her elektrik devresinin temelidir.',
      'en': 'Voltage equals current times resistance — the basis of every electric circuit.',
    },
  ),
];
