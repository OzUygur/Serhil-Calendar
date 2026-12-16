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
  DailyFact(
    formula: 'P = 2 · (a + b)',
    title: {'ug': 'تىك تۆتبۇلۇڭنىڭ پېرىمېتىرى', 'tr': 'Dikdörtgenin çevresi', 'en': 'Perimeter of a rectangle'},
    meaning: {
      'ug': 'تىك تۆتبۇلۇڭنىڭ پېرىمېتىرى ئۇزۇنلۇقى بىلەن كەڭلىكى يىغىندىسىنىڭ ئىككى ھەسسىسىگە تەڭ.',
      'tr': 'Dikdörtgenin çevresi, uzun ve kısa kenarın toplamının iki katıdır.',
      'en': 'The perimeter is twice the sum of the length and the width.',
    },
  ),
  DailyFact(
    formula: 'A = a · b',
    title: {'ug': 'تىك تۆتبۇلۇڭنىڭ يۈزى', 'tr': 'Dikdörtgenin alanı', 'en': 'Area of a rectangle'},
    meaning: {
      'ug': 'يۈز = ئۇزۇنلۇق × كەڭلىك. 5 m × 4 m لىق ئۆينىڭ يۈزى 20 m².',
      'tr': 'Alan = uzunluk × genişlik. 5 m × 4 m bir odanın alanı 20 m²’dir.',
      'en': 'Area = length × width. A 5 m × 4 m room has an area of 20 m².',
    },
  ),
  DailyFact(
    formula: 'A = (a · h) / 2',
    title: {'ug': 'ئۈچبۇلۇڭنىڭ يۈزى', 'tr': 'Üçgenin alanı', 'en': 'Area of a triangle'},
    meaning: {
      'ug': 'ئۈچبۇلۇڭنىڭ يۈزى ئاساسى بىلەن ئېگىزلىكىنىڭ كۆپەيتمىسىنىڭ يېرىمىغا تەڭ.',
      'tr': 'Üçgenin alanı, taban ile yüksekliğin çarpımının yarısıdır.',
      'en': 'A triangle’s area is half of its base times its height.',
    },
  ),
  DailyFact(
    formula: 'C = 2 · π · r',
    title: {'ug': 'دائىرىنىڭ ئايلانمىسى', 'tr': 'Çemberin çevresi', 'en': 'Circumference of a circle'},
    meaning: {
      'ug': 'رادىئۇسى 1 m بولغان چەمبەرنىڭ ئۇزۇنلۇقى تەخمىنەن 6.28 m.',
      'tr': 'Yarıçapı 1 m olan bir çemberin çevresi yaklaşık 6,28 m’dir.',
      'en': 'A circle with a 1 m radius is about 6.28 m around.',
    },
  ),
  DailyFact(
    formula: 'V = a³',
    title: {'ug': 'كۇبنىڭ ھەجىمى', 'tr': 'Küpün hacmi', 'en': 'Volume of a cube'},
    meaning: {
      'ug': 'قىرىنىڭ ئۇزۇنلۇقى 2 cm بولغان كۇبنىڭ ھەجىمى 8 cm³.',
      'tr': 'Bir kenarı 2 cm olan küpün hacmi 8 cm³’tür.',
      'en': 'A cube with 2 cm edges holds 8 cm³.',
    },
  ),
  DailyFact(
    formula: 'V = π · r² · h',
    title: {'ug': 'سىلىندىرنىڭ ھەجىمى', 'tr': 'Silindirin hacmi', 'en': 'Volume of a cylinder'},
    meaning: {
      'ug': 'ئاساس يۈزى ئېگىزلىككە كۆپەيتىلىدۇ؛ ئىستاكان ۋە تۇرۇبىلارغا ماس.',
      'tr': 'Taban alanı yükseklikle çarpılır; bardak ve borular için kullanılır.',
      'en': 'Base area times height – think of a glass or a pipe.',
    },
  ),
  DailyFact(
    formula: 'V = (4 / 3) · π · r³',
    title: {'ug': 'شارنىڭ ھەجىمى', 'tr': 'Kürenin hacmi', 'en': 'Volume of a sphere'},
    meaning: {
      'ug': 'رادىئۇس ئىككى ھەسسە ئاشسا، شارنىڭ ھەجىمى 8 ھەسسە ئاشىدۇ.',
      'tr': 'Yarıçap iki katına çıkarsa kürenin hacmi 8 katına çıkar.',
      'en': 'Double the radius and the volume grows 8 times.',
    },
  ),
  DailyFact(
    formula: 'a² − b² = (a − b)(a + b)',
    title: {'ug': 'كۋادراتلار ئايرىمىسى', 'tr': 'İki kare farkı', 'en': 'Difference of squares'},
    meaning: {
      'ug': 'كاللىدا ھېسابلاش: 51 · 49 = 50² − 1² = 2499.',
      'tr': 'Zihinden hesap: 51 · 49 = 50² − 1² = 2499.',
      'en': 'Mental math: 51 · 49 = 50² − 1² = 2499.',
    },
  ),
  DailyFact(
    formula: '(a − b)² = a² − 2ab + b²',
    title: {'ug': 'ئايرىمىنىڭ كۋادراتى', 'tr': 'Farkın karesi', 'en': 'Square of a difference'},
    meaning: {
      'ug': 'مەسىلەن: 19² = 400 − 40 + 1 = 361.',
      'tr': 'Örnek: 19² = 400 − 40 + 1 = 361.',
      'en': 'Example: 19² = 400 − 40 + 1 = 361.',
    },
  ),
  DailyFact(
    formula: 'aᵐ · aⁿ = aᵐ⁺ⁿ',
    title: {'ug': 'دەرىجە قائىدىسى', 'tr': 'Üslü sayılarda çarpma', 'en': 'Multiplying powers'},
    meaning: {
      'ug': 'ئاساسى ئوخشاش دەرىجىلەر كۆپەيتىلگەندە كۆرسەتكۈچلەر قوشۇلىدۇ: 2³ · 2² = 2⁵ = 32.',
      'tr': 'Tabanlar aynıysa üsler toplanır: 2³ · 2² = 2⁵ = 32.',
      'en': 'Same base: add the exponents. 2³ · 2² = 2⁵ = 32.',
    },
  ),
  DailyFact(
    formula: 'a⁰ = 1   (a ≠ 0)',
    title: {'ug': 'نۆلىنچى دەرىجە', 'tr': 'Sıfırıncı kuvvet', 'en': 'Power of zero'},
    meaning: {
      'ug': 'نۆلدىن باشقا ھەر قانداق ساننىڭ نۆلىنچى دەرىجىسى 1 گە تەڭ.',
      'tr': 'Sıfır dışındaki her sayının sıfırıncı kuvveti 1’dir.',
      'en': 'Any non-zero number to the power 0 is 1.',
    },
  ),
  DailyFact(
    formula: 'x · p / 100',
    title: {'ug': 'پىرسەنت ھېسابلاش', 'tr': 'Yüzde hesabı', 'en': 'Percentages'},
    meaning: {
      'ug': '200 نىڭ %15 ى = 200 · 15 / 100 = 30.',
      'tr': '200’ün %15’i = 200 · 15 / 100 = 30.',
      'en': '15% of 200 = 200 · 15 / 100 = 30.',
    },
  ),
  DailyFact(
    formula: 'a/b + c/d = (a·d + b·c) / (b·d)',
    title: {'ug': 'كەسىرلەرنى قوشۇش', 'tr': 'Kesirlerle toplama', 'en': 'Adding fractions'},
    meaning: {
      'ug': 'مەخرەجلەرنى ئورتاق قىلىپ قوشىمىز: 1/2 + 1/3 = 5/6.',
      'tr': 'Paydalar eşitlenir, sonra toplanır: 1/2 + 1/3 = 5/6.',
      'en': 'Make a common denominator first: 1/2 + 1/3 = 5/6.',
    },
  ),
  DailyFact(
    formula: 'a : b = c : d  ⇒  a · d = b · c',
    title: {'ug': 'تاناسىپ', 'tr': 'Orantı', 'en': 'Proportion'},
    meaning: {
      'ug': '3 كىلوگرام ئالما 60 يۈەن بولسا، 5 كىلوگرامى 100 يۈەن بولىدۇ.',
      'tr': '3 kg elma 60 TL ise 5 kg elma 100 TL’dir.',
      'en': 'If 3 kg of apples cost 60, then 5 kg cost 100.',
    },
  ),
  DailyFact(
    formula: 'y = m · x + n',
    title: {'ug': 'تۈز سىزىق تەڭلىمىسى', 'tr': 'Doğru denklemi', 'en': 'Equation of a line'},
    meaning: {
      'ug': 'm – يانتۇلۇق، n – سىزىقنىڭ y ئوقىنى كېسىپ ئۆتىدىغان نۇقتىسى.',
      'tr': 'm eğimdir, n doğrunun y eksenini kestiği noktadır.',
      'en': 'm is the slope, n is where the line crosses the y-axis.',
    },
  ),
  DailyFact(
    formula: 'm = (y₂ − y₁) / (x₂ − x₁)',
    title: {'ug': 'يانتۇلۇق', 'tr': 'Eğim', 'en': 'Slope'},
    meaning: {
      'ug': 'ئىككى نۇقتا ئارىسىدىكى «ئۆرلەش ÷ يۈرۈش». m مۇسبەت بولسا سىزىق ئۆرلەيدۇ.',
      'tr': 'İki nokta arasındaki “yükselme ÷ ilerleme”. m pozitifse doğru yükselir.',
      'en': '“Rise over run” between two points. Positive m means the line goes up.',
    },
  ),
  DailyFact(
    formula: 'd = √((x₂ − x₁)² + (y₂ − y₁)²)',
    title: {'ug': 'ئىككى نۇقتا ئارىلىقى', 'tr': 'İki nokta arası uzaklık', 'en': 'Distance between two points'},
    meaning: {
      'ug': 'پىفاگور تېئورېمىسىنىڭ كوئوردىناتلاردىكى شەكلى.',
      'tr': 'Koordinat düzleminde Pisagor teoreminin kendisidir.',
      'en': 'It is the Pythagorean theorem on the coordinate plane.',
    },
  ),
  DailyFact(
    formula: '(n − 2) · 180°',
    title: {'ug': 'كۆپبۇلۇڭنىڭ ئىچكى بۇلۇڭلىرى', 'tr': 'Çokgenin iç açıları toplamı', 'en': 'Interior angles of a polygon'},
    meaning: {
      'ug': 'n تەرەپلىك كۆپبۇلۇڭ: تۆتبۇلۇڭدا 360°، بەشبۇلۇڭدا 540°.',
      'tr': 'n kenarlı çokgen: dörtgende 360°, beşgende 540°.',
      'en': 'An n-sided polygon: 360° for a quadrilateral, 540° for a pentagon.',
    },
  ),
  DailyFact(
    formula: 'x̄ = (x₁ + x₂ + … + xₙ) / n',
    title: {'ug': 'ئوتتۇرىچە قىممەت', 'tr': 'Aritmetik ortalama', 'en': 'Arithmetic mean'},
    meaning: {
      'ug': 'بارلىق قىممەتلەرنىڭ يىغىندىسى ئۇلارنىڭ سانىغا بۆلۈنىدۇ: (70 + 80 + 90) / 3 = 80.',
      'tr': 'Tüm değerler toplanıp sayısına bölünür: (70 + 80 + 90) / 3 = 80.',
      'en': 'Add all values and divide by how many: (70 + 80 + 90) / 3 = 80.',
    },
  ),
  DailyFact(
    formula: 'n! = 1 · 2 · 3 · … · n',
    title: {'ug': 'فاكتورىيال', 'tr': 'Faktöriyel', 'en': 'Factorial'},
    meaning: {
      'ug': '5 كىتابنى 5! = 120 خىل تەرتىپتە تىزغىلى بولىدۇ.',
      'tr': '5 kitap rafa 5! = 120 farklı şekilde dizilebilir.',
      'en': '5 books can be arranged on a shelf in 5! = 120 ways.',
    },
  ),
  DailyFact(
    formula: 'P(A) = m / n',
    title: {'ug': 'ئېھتىماللىق', 'tr': 'Olasılık', 'en': 'Probability'},
    meaning: {
      'ug': 'ماس نەتىجىلەر ÷ بارلىق نەتىجىلەر. چىكىدە 6 چىقىش ئېھتىماللىقى 1/6.',
      'tr': 'İstenen durumlar ÷ tüm durumlar. Zarda 6 gelme olasılığı 1/6’dır.',
      'en': 'Favourable outcomes ÷ all outcomes. Rolling a 6 on a die: 1/6.',
    },
  ),
  DailyFact(
    formula: '2, 3, 5, 7, 11, 13, 17, 19, …',
    title: {'ug': 'تۈپ سانلار', 'tr': 'Asal sayılar', 'en': 'Prime numbers'},
    meaning: {
      'ug': 'پەقەت 1 گە ۋە ئۆزىگە بۆلۈنىدىغان، 1 دىن چوڭ سانلار. 2 بىردىنبىر جۈپ تۈپ سان.',
      'tr': 'Yalnızca 1’e ve kendisine bölünen, 1’den büyük sayılar. 2 tek çift asal sayıdır.',
      'en': 'Numbers above 1 divisible only by 1 and themselves. 2 is the only even prime.',
    },
  ),
  DailyFact(
    formula: 'log₁₀ 1000 = 3  ⇔  10³ = 1000',
    title: {'ug': 'لوگارىفم', 'tr': 'Logaritma', 'en': 'Logarithm'},
    meaning: {
      'ug': 'لوگارىفم «ئاساسنى قانچىنچى دەرىجىگە كۆتۈرۈش كېرەك؟» دېگەن سوئالغا جاۋاب بېرىدۇ.',
      'tr': 'Logaritma “tabanı kaçıncı kuvvete yükseltmeliyim?” sorusunun cevabıdır.',
      'en': 'A logarithm answers “to what power must I raise the base?”.',
    },
  ),
  DailyFact(
    formula: 'π = C / d ≈ 3.14159…',
    title: {'ug': 'π سانى', 'tr': 'Pi sayısı', 'en': 'The number π'},
    meaning: {
      'ug': 'ھەر قانداق چەمبەرنىڭ ئايلانمىسىنىڭ دىئامېتىرىغا نىسبىتى. ئۇنىڭ خانىلىرى ئاخىرلاشمايدۇ.',
      'tr': 'Her çemberin çevresinin çapına oranıdır; ondalık basamakları hiç bitmez.',
      'en': 'The ratio of any circle’s circumference to its diameter; its digits never end.',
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
  DailyFact(
    formula: 'v = s / t',
    title: {'ug': 'سۈرئەت', 'tr': 'Hız', 'en': 'Speed'},
    meaning: {
      'ug': 'سۈرئەت = ئارىلىق ÷ ۋاقىت. 2 سائەتتە 120 km = 60 km/h.',
      'tr': 'Hız = yol ÷ zaman. 2 saatte 120 km = 60 km/sa.',
      'en': 'Speed = distance ÷ time. 120 km in 2 hours = 60 km/h.',
    },
  ),
  DailyFact(
    formula: 'ρ = m / V',
    title: {'ug': 'زىچلىق', 'tr': 'Yoğunluk', 'en': 'Density'},
    meaning: {
      'ug': 'سۇنىڭ زىچلىقى 1 g/cm³. زىچلىقى سۇدىن كىچىك نەرسىلەر سۇدا لەيلەيدۇ.',
      'tr': 'Suyun yoğunluğu 1 g/cm³’tür; yoğunluğu sudan küçük cisimler yüzer.',
      'en': 'Water is 1 g/cm³; anything less dense than water floats.',
    },
  ),
  DailyFact(
    formula: 'p = F / A',
    title: {'ug': 'بېسىم', 'tr': 'Basınç', 'en': 'Pressure'},
    meaning: {
      'ug': 'ئوخشاش كۈچ كىچىك يۈزگە چۈشسە بېسىم چوڭىيىدۇ – شۇڭا پىچاقنىڭ بىسى ئۆتكۈر بولىدۇ.',
      'tr': 'Aynı kuvvet küçük yüzeye uygulanırsa basınç artar; bu yüzden bıçak keskin olur.',
      'en': 'The same force on a smaller area means more pressure – that is why knives cut.',
    },
  ),
  DailyFact(
    formula: 'W = F · s',
    title: {'ug': 'خىزمەت', 'tr': 'İş', 'en': 'Work'},
    meaning: {
      'ug': 'كۈچ نەرسىنى ئۆز يۆنىلىشىدە يۆتكىگەندە خىزمەت ئىشلەنگەن بولىدۇ. بىرلىكى جۇل (J).',
      'tr': 'Kuvvet cismi kendi yönünde hareket ettirirse iş yapılır. Birimi joule (J).',
      'en': 'Work is done when a force moves an object along its direction. Unit: joule (J).',
    },
  ),
  DailyFact(
    formula: 'P = W / t',
    title: {'ug': 'قۇۋۋەت', 'tr': 'Güç', 'en': 'Power'},
    meaning: {
      'ug': 'ۋاقىت بىرلىكىدە ئىشلەنگەن خىزمەت. 1 ۋات = سېكۇنتىغا 1 جۇل.',
      'tr': 'Birim zamanda yapılan iştir. 1 watt = saniyede 1 joule.',
      'en': 'Work done per unit of time. 1 watt = 1 joule per second.',
    },
  ),
  DailyFact(
    formula: 'Eₖ = ½ · m · v²',
    title: {'ug': 'ھەرىكەت ئېنېرگىيىسى', 'tr': 'Kinetik enerji', 'en': 'Kinetic energy'},
    meaning: {
      'ug': 'سۈرئەت ئىككى ھەسسە ئاشسا، ھەرىكەت ئېنېرگىيىسى تۆت ھەسسە ئاشىدۇ.',
      'tr': 'Hız iki katına çıkarsa kinetik enerji dört katına çıkar.',
      'en': 'Double the speed and the kinetic energy becomes four times larger.',
    },
  ),
  DailyFact(
    formula: 'Eₚ = m · g · h',
    title: {'ug': 'ئورۇن ئېنېرگىيىسى', 'tr': 'Potansiyel enerji', 'en': 'Potential energy'},
    meaning: {
      'ug': 'ئېگىزگە كۆتۈرۈلگەن نەرسە ئېنېرگىيە توپلايدۇ؛ چۈشكەندە ئۇ ھەرىكەت ئېنېرگىيىسىگە ئايلىنىدۇ.',
      'tr': 'Yükseğe kaldırılan cisim enerji depolar; düşerken bu enerji kinetik enerjiye dönüşür.',
      'en': 'Lifting something stores energy; as it falls the energy turns into motion.',
    },
  ),
  DailyFact(
    formula: 'G = m · g',
    title: {'ug': 'ئېغىرلىق ۋە ماسسا', 'tr': 'Ağırlık ve kütle', 'en': 'Weight and mass'},
    meaning: {
      'ug': 'ماسسا ئۆزگەرمەيدۇ، ئېغىرلىق تارتىش كۈچىگە باغلىق: ئايدا ئېغىرلىقىڭىز تەخمىنەن 6 ھەسسە يېنىك.',
      'tr': 'Kütle değişmez, ağırlık yer çekimine bağlıdır: Ay’da yaklaşık 6 kat hafif olursunuz.',
      'en': 'Mass stays the same; weight depends on gravity – on the Moon you weigh about 6 times less.',
    },
  ),
  DailyFact(
    formula: 'F₁₂ = −F₂₁',
    title: {'ug': 'نيۇتوننىڭ ئۈچىنچى قانۇنى', 'tr': 'Etki – tepki', 'en': 'Action and reaction'},
    meaning: {
      'ug': 'ھەر بىر تەسىرگە تەڭ ۋە قارشى يۆنىلىشتىكى تەسىر بار – راكېتا شۇنداق ئۇچىدۇ.',
      'tr': 'Her etkiye eşit ve zıt yönlü bir tepki vardır; roketler bu sayede uçar.',
      'en': 'Every action has an equal and opposite reaction – that is how rockets fly.',
    },
  ),
  DailyFact(
    formula: 'Eₖ + Eₚ = const',
    title: {'ug': 'ئېنېرگىيىنىڭ ساقلىنىشى', 'tr': 'Enerjinin korunumu', 'en': 'Conservation of energy'},
    meaning: {
      'ug': 'ئېنېرگىيە يوقالمايدۇ ۋە يوقتىن پەيدا بولمايدۇ، پەقەت بىر شەكىلدىن يەنە بىر شەكىلگە ئۆتىدۇ.',
      'tr': 'Enerji yoktan var edilemez, var olan yok edilemez; yalnızca biçim değiştirir.',
      'en': 'Energy is never created or destroyed; it only changes form.',
    },
  ),
  DailyFact(
    formula: 'P = U · I',
    title: {'ug': 'ئېلېكتر قۇۋۋىتى', 'tr': 'Elektriksel güç', 'en': 'Electric power'},
    meaning: {
      'ug': '220 V دا 0.5 A توك ئۆتسە قۇۋۋەت 110 W بولىدۇ.',
      'tr': '220 V’ta 0,5 A çeken bir cihazın gücü 110 W’tır.',
      'en': 'A device drawing 0.5 A at 220 V uses 110 W.',
    },
  ),
  DailyFact(
    formula: 'Q = m · c · ΔT',
    title: {'ug': 'ئىسسىقلىق مىقدارى', 'tr': 'Isı miktarı', 'en': 'Heat'},
    meaning: {
      'ug': '1 kg سۇنى 1 °C ئىسسىتىش ئۈچۈن تەخمىنەن 4200 J ئېنېرگىيە كېرەك.',
      'tr': '1 kg suyu 1 °C ısıtmak için yaklaşık 4200 J enerji gerekir.',
      'en': 'Warming 1 kg of water by 1 °C takes about 4200 J.',
    },
  ),
  DailyFact(
    formula: 'v ≈ 340 m/s',
    title: {'ug': 'ئاۋاز سۈرئىتى', 'tr': 'Sesin hızı', 'en': 'Speed of sound'},
    meaning: {
      'ug': 'چاقماقتىن كېيىن گۈلدۈرماما 3 سېكۇنتتا ئاڭلانسا، بوران تەخمىنەن 1 km يىراقلىقتا.',
      'tr': 'Şimşekten 3 saniye sonra gök gürlerse fırtına yaklaşık 1 km uzaktadır.',
      'en': 'Thunder 3 seconds after lightning means the storm is about 1 km away.',
    },
  ),
  DailyFact(
    formula: 'v = λ · f',
    title: {'ug': 'دولقۇن تەڭلىمىسى', 'tr': 'Dalga denklemi', 'en': 'Wave equation'},
    meaning: {
      'ug': 'دولقۇن سۈرئىتى = دولقۇن ئۇزۇنلۇقى × چاستوتا؛ ئاۋاز، نۇر ۋە رادىئو دولقۇنلىرىغا ماس.',
      'tr': 'Dalga hızı = dalga boyu × frekans; ses, ışık ve radyo dalgaları için geçerlidir.',
      'en': 'Wave speed = wavelength × frequency – for sound, light and radio alike.',
    },
  ),
  DailyFact(
    formula: 'F = G · m₁ · m₂ / r²',
    title: {'ug': 'ئومۇمىي تارتىش كۈچى', 'tr': 'Evrensel çekim yasası', 'en': 'Universal gravitation'},
    meaning: {
      'ug': 'ماسسىلار ئارىلىقى ئىككى ھەسسە ئاشسا، تارتىش كۈچى تۆت ھەسسە ئازىيىدۇ.',
      'tr': 'Kütleler arası uzaklık iki katına çıkarsa çekim kuvveti dörtte birine iner.',
      'en': 'Double the distance and gravity drops to a quarter.',
    },
  ),
  DailyFact(
    formula: 'θ₁ = θ₂',
    title: {'ug': 'نۇرنىڭ قايتىشى', 'tr': 'Işığın yansıması', 'en': 'Reflection of light'},
    meaning: {
      'ug': 'چۈشۈش بۇلۇڭى قايتىش بۇلۇڭىغا تەڭ – ئەينەكتىكى سۈرەت شۇنداق ھاسىل بولىدۇ.',
      'tr': 'Gelme açısı yansıma açısına eşittir; aynadaki görüntü böyle oluşur.',
      'en': 'The angle of incidence equals the angle of reflection – that is how mirrors work.',
    },
  ),
  DailyFact(
    formula: 'T(K) = T(°C) + 273',
    title: {'ug': 'كېلۋىن تېمپېراتۇرىسى', 'tr': 'Kelvin sıcaklığı', 'en': 'Kelvin temperature'},
    meaning: {
      'ug': '0 K – مۇتلەق نۆل، ئەڭ تۆۋەن تېمپېراتۇرا (−273 °C).',
      'tr': '0 K mutlak sıfırdır; olabilecek en düşük sıcaklık (−273 °C).',
      'en': '0 K is absolute zero, the coldest possible temperature (−273 °C).',
    },
  ),
  DailyFact(
    formula: 'pH:  0 … 7 … 14',
    title: {'ug': 'pH كۆرسەتكۈچى', 'tr': 'pH ölçeği', 'en': 'pH scale'},
    meaning: {
      'ug': '7 دىن تۆۋەن – كىسلاتا (لىمون)، 7 – نېيترال (سۇ)، 7 دىن يۇقىرى – ئىشقار (سوپۇن).',
      'tr': '7’den küçük asit (limon), 7 nötr (su), 7’den büyük baz (sabun).',
      'en': 'Below 7 is acidic (lemon), 7 is neutral (water), above 7 is basic (soap).',
    },
  ),
  DailyFact(
    formula: 'p⁺  n⁰  e⁻',
    title: {'ug': 'ئاتوم قۇرۇلمىسى', 'tr': 'Atomun yapısı', 'en': 'Structure of the atom'},
    meaning: {
      'ug': 'يادرودا پروتون ۋە نېيترون، ئەتراپىدا ئېلېكترونلار بار. پروتونلار سانى ئېلېمېنتنى بەلگىلەيدۇ.',
      'tr': 'Çekirdekte proton ve nötron, çevresinde elektronlar bulunur. Proton sayısı elementi belirler.',
      'en': 'Protons and neutrons sit in the nucleus, electrons around it. The number of protons decides the element.',
    },
  ),
  DailyFact(
    formula: '2H₂ + O₂ → 2H₂O',
    title: {'ug': 'ماسسىنىڭ ساقلىنىشى', 'tr': 'Kütlenin korunumu', 'en': 'Conservation of mass'},
    meaning: {
      'ug': 'خىمىيىلىك رېئاكسىيەدە ئاتوملار يوقالمايدۇ، پەقەت قايتا بىرىكىدۇ.',
      'tr': 'Kimyasal tepkimede atomlar kaybolmaz, yalnızca yeniden düzenlenir.',
      'en': 'In a chemical reaction atoms are never lost, only rearranged.',
    },
  ),
  DailyFact(
    formula: 'C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O',
    title: {'ug': 'ھۈجەيرە نەپەسلىنىشى', 'tr': 'Hücresel solunum', 'en': 'Cellular respiration'},
    meaning: {
      'ug': 'ھۈجەيرىلەر گلۇكوزىنى ئوكسىگېن بىلەن كۆيدۈرۈپ ئېنېرگىيە ئالىدۇ – فوتوسىنتېزنىڭ ئەكسىچە.',
      'tr': 'Hücreler glikozu oksijenle yakarak enerji elde eder; fotosentezin tersidir.',
      'en': 'Cells burn glucose with oxygen to get energy – the reverse of photosynthesis.',
    },
  ),
  DailyFact(
    formula: 'DNA → RNA → Protein',
    title: {'ug': 'گېنېتىكىنىڭ ئاساسى', 'tr': 'Genetiğin temeli', 'en': 'The central dogma'},
    meaning: {
      'ug': 'DNA دىكى ئۇچۇر RNA غا كۆچۈرۈلىدۇ، ئاندىن ئۇنىڭدىن ئاقسىل ياسىلىدۇ.',
      'tr': 'DNA’daki bilgi RNA’ya kopyalanır, RNA’dan da protein üretilir.',
      'en': 'Information in DNA is copied to RNA, which is then used to build proteins.',
    },
  ),
  DailyFact(
    formula: '1 yr ≈ 365.25 d',
    title: {'ug': 'يەرنىڭ ئايلىنىشى', 'tr': 'Dünya’nın hareketleri', 'en': 'Earth’s motion'},
    meaning: {
      'ug': 'يەر ئۆز ئوقى ئەتراپىدا 24 سائەتتە، قۇياش ئەتراپىدا 365.25 كۈندە بىر قېتىم ئايلىنىدۇ؛ شۇڭا 4 يىلدا بىر كەبىسە يىل بار.',
      'tr': 'Dünya kendi ekseni etrafında 24 saatte, Güneş etrafında 365,25 günde döner; bu yüzden 4 yılda bir artık yıl vardır.',
      'en': 'Earth spins once in 24 hours and orbits the Sun in 365.25 days – hence a leap year every 4 years.',
    },
  ),
  DailyFact(
    formula: '≈ 150 000 000 km',
    title: {'ug': 'قۇياش بىلەن يەرنىڭ ئارىلىقى', 'tr': 'Güneş ile Dünya arası', 'en': 'Distance to the Sun'},
    meaning: {
      'ug': 'قۇياش نۇرى يەرگە تەخمىنەن 8 مىنۇت 20 سېكۇنتتا يېتىپ كېلىدۇ.',
      'tr': 'Güneş ışığı Dünya’ya yaklaşık 8 dakika 20 saniyede ulaşır.',
      'en': 'Sunlight takes about 8 minutes 20 seconds to reach us.',
    },
  ),
  DailyFact(
    formula: 'H₂O ≈ 60 %',
    title: {'ug': 'بەدەندىكى سۇ', 'tr': 'Vücudumuzdaki su', 'en': 'Water in the body'},
    meaning: {
      'ug': 'چوڭلارنىڭ بەدىنىنىڭ تەخمىنەن %60 ى سۇ؛ كۈنىگە يېتەرلىك سۇ ئىچىش مۇھىم.',
      'tr': 'Yetişkin vücudunun yaklaşık %60’ı sudur; gün içinde yeterince su içmek önemlidir.',
      'en': 'About 60% of an adult’s body is water – drinking enough every day matters.',
    },
  ),
];
