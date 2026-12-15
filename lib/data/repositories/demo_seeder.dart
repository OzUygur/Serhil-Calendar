import '../models/app_settings.dart';
import '../models/calendar_event.dart';
import '../models/day_journal.dart';
import '../models/goal.dart';
import '../models/habit.dart';
import '../models/recurrence.dart';
import '../models/shared_calendar.dart';
import '../models/task_item.dart';
import 'providers.dart';

/// Sample workspace content per persona, so a first run shows a living
/// calendar instead of empty screens. Titles follow the chosen language.
class DemoSeed {
  DemoSeed(this.events, this.tasks, this.goals, this.habits, this.calendars, [this.journal = const []]);
  final List<CalendarEvent> events;
  final List<TaskItem> tasks;
  final List<Goal> goals;
  final List<Habit> habits;
  final List<SharedCalendar> calendars;
  final List<DayJournal> journal;
}

class DemoSeeder {
  DemoSeeder(this.lang, this.now);
  final String lang;
  final DateTime now;

  static const _t = <String, List<String>>{
    // key: [en, tr, ug]
    'prioPlan': ['Plan tomorrow in 10 minutes', 'Yarını 10 dakikada planla', 'ئەتىنى 10 مىنۇتتا پىلانلاش'],
    'prioCall': ['Call my parents', 'Anne babamı ara', 'ئاتا-ئانامغا تېلېفون قىلىش'],
    'gratHealth': ['Good health and a calm morning', 'Sağlık ve sakin bir sabah', 'ساغلاملىق ۋە تىنچ بىر سەھەر'],
    'gratFamily': ['A warm dinner with family', 'Ailemle sıcak bir akşam yemeği', 'ئائىلەم بىلەن ئىللىق كەچلىك تاماق'],
    'notesDemo': ['Bring the charger · buy bread on the way home', 'Şarj aletini al · eve dönerken ekmek al', 'توكلىغۇچنى ئېلىۋېلىش · قايتىشتا نان ئېلىش'],
    'water': ['Drink water', 'Su iç', 'سۇ ئىچىش'],
    'exercise': ['Exercise', 'Egzersiz', 'چېنىقىش'],
    'reading': ['Read 20 pages', '20 sayfa oku', '20 بەت كىتاب ئوقۇش'],
    'study': ['Study 1 hour', '1 saat ders çalış', '1 سائەت ئۆگىنىش'],
    'standup': ['Team stand-up', 'Ekip toplantısı', 'گۇرۇپپا قىسقا يىغىنى'],
    'oneOnOne': ['1:1 with Aynur', 'Aynur ile birebir', 'ئاينۇر بىلەن يەككە سۆھبەت'],
    'client': ['Client meeting', 'Müşteri toplantısı', 'خېرىدار بىلەن يىغىن'],
    'budget': ['Budget review', 'Bütçe değerlendirmesi', 'خامچوت تەكشۈرۈش يىغىنى'],
    'board': ['Board meeting', 'Yönetim kurulu toplantısı', 'مۇدىرىيەت يىغىنى'],
    'team': ['Product team', 'Ürün ekibi', 'مەھسۇلات گۇرۇپپىسى'],
    'launch': ['Mobile app launch', 'Mobil uygulama lansmanı', 'يانفون ئەپىنى ئېلان قىلىش'],
    'msDesign': ['Design approved', 'Tasarım onaylandı', 'لايىھە تەستىقلاندى'],
    'msBeta': ['Beta release', 'Beta sürümü', 'سىناق نەشرى'],
    'msStore': ['Store launch', 'Mağazada yayın', 'دۇكانغا چىقىرىش'],
    'report': ['Prepare Q1 report', 'Q1 raporunu hazırla', '1-پەسىل دوكلاتىنى تەييارلاش'],
    'reviewDesign': ['Review designs', 'Tasarımları incele', 'لايىھەلەرنى تەكشۈرۈش'],
    'hiring': ['Hiring plan', 'İşe alım planı', 'خادىم قوبۇل قىلىش پىلانى'],
    'clientCall': ['Client call', 'Müşteri görüşmesi', 'خېرىدار بىلەن تېلېفون'],
    'dentist': ['Dentist', 'Diş hekimi', 'چىش دوختۇرى'],
    'rent': ['Pay rent', 'Kirayı öde', 'ئۆي ئىجارىسىنى تۆلەش'],
    'fixBug': ['Fix login bug', 'Giriş hatasını düzelt', 'كىرىش خاتالىقىنى تۈزىتىش'],
    'emails': ['Answer emails', 'E-postaları yanıtla', 'ئېلخەتلەرگە جاۋاب يېزىش'],
    'slides': ['Prepare presentation', 'Sunum hazırla', 'دوكلات ماتېرىيالى تەييارلاش'],
    'expenses': ['Submit expenses', 'Masrafları gönder', 'چىقىم ھېساباتىنى تاپشۇرۇش'],
    'certif': ['Get cloud certification', 'Bulut sertifikası al', 'بۇلۇت گۇۋاھنامىسى ئېلىش'],
    'msCourse': ['Finish online course', 'Online kursu bitir', 'تور دەرسىنى تاماملاش'],
    'msExam': ['Pass the exam', 'Sınavı geç', 'ئىمتىھاندىن ئۆتۈش'],
    'math7': ['Math · 7A', 'Matematik · 7A', 'ماتېماتىكا · 7A'],
    'phys8': ['Physics · 8B', 'Fizik · 8B', 'فىزىكا · 8B'],
    'math9': ['Math · 9C', 'Matematik · 9C', 'ماتېماتىكا · 9C'],
    'lab': ['Science lab', 'Fen laboratuvarı', 'تەجرىبىخانا'],
    'parents': ['Parent meeting', 'Veli toplantısı', 'ئاتا-ئانىلار يىغىنى'],
    'midterm7': ['7A midterm exam', '7A ara sınavı', '7A ئوتتۇرا مەۋسۇم ئىمتىھانى'],
    'classCal': ['Class 7A · Parents', '7A Sınıfı · Veliler', '7A سىنىپى · ئاتا-ئانىلار'],
    'prepSlides': ['Prepare slides: fractions', 'Slayt hazırla: kesirler', 'سلايد تەييارلاش: كەسىرلەر'],
    'worksheets': ['Print worksheets', 'Çalışma kağıtlarını yazdır', 'مەشىق قەغىزىنى بېسىش'],
    'grade': ['Grade 7A quizzes', '7A quizlerini notlandır', '7A سىناقلىرىغا نومۇر قويۇش'],
    'curriculum': ['Finish term curriculum', 'Dönem müfredatını tamamla', 'مەۋسۇم ئوقۇتۇش پىلانىنى تاماملاش'],
    'calculus': ['Calculus', 'Kalkülüs', 'ئالىي ماتېماتىكا'],
    'history': ['History', 'Tarih', 'تارىخ'],
    'programming': ['Programming', 'Programlama', 'پروگرامما تۈزۈش'],
    'calcExam': ['Calculus midterm', 'Kalkülüs ara sınavı', 'ئالىي ماتېماتىكا ئىمتىھانى'],
    'essay': ['History essay', 'Tarih ödevi', 'تارىخ ماقالىسى'],
    'problemSet': ['Problem set 5', 'Problem seti 5', '5-مەسىلە توپلىمى'],
    'groupCal': ['Study group', 'Çalışma grubu', 'ئۆگىنىش گۇرۇپپىسى'],
    'ielts': ['IELTS 7.0', 'IELTS 7.0', 'IELTS 7.0'],
    'msVocab': ['3000 words vocabulary', '3000 kelime', '3000 سۆز يادلاش'],
    'msMock': ['Score 6.5 in mock test', 'Deneme sınavında 6.5', 'سىناق ئىمتىھانىدا 6.5'],
    'msReal': ['Take the real exam', 'Gerçek sınava gir', 'رەسمىي ئىمتىھانغا قاتنىشىش'],
    'mockTest': ['IELTS mock test', 'IELTS deneme sınavı', 'IELTS سىناق ئىمتىھانى'],
    'family': ['Family dinner', 'Aile yemeği', 'ئائىلە كەچلىك تامىقى'],
    'family2': ['Family', 'Aile', 'ئائىلە'],
  };

  String t(String key) {
    final row = _t[key]!;
    return switch (lang) { 'tr' => row[1], 'ug' => row[2], _ => row[0] };
  }

  DateTime _at(int dayOffset, int h, [int m = 0]) => DateTime(now.year, now.month, now.day + dayOffset, h, m);

  DateTime _nextWeekday(int weekday, int h, [int m = 0]) {
    final diff = (weekday - now.weekday) % 7;
    return _at(diff, h, m);
  }

  CalendarEvent _ev(String key, DateTime start, int minutes,
      {EventCategory cat = EventCategory.work,
      ReminderKind kind = ReminderKind.general,
      RecurrenceRule? rule,
      String? calendarId,
      EventLocation? location,
      bool allDay = false,
      List<int> reminders = const [10]}) {
    // Recurring series start a few weeks back so the past also looks real.
    final s = rule == null ? start : start.subtract(const Duration(days: 28));
    return CalendarEvent(
      id: newId(),
      title: t(key),
      start: s,
      end: allDay ? DateTime(s.year, s.month, s.day + 1) : s.add(Duration(minutes: minutes)),
      allDay: allDay,
      category: cat,
      kind: kind,
      recurrence: rule,
      calendarId: calendarId,
      location: location,
      reminderMinutes: reminders,
    );
  }

  TaskItem _task(String key,
          {int? dueDays,
          bool urgent = false,
          bool important = false,
          TaskPriority p = TaskPriority.medium,
          int est = 45,
          String? assignee,
          String? goalId,
          EventCategory cat = EventCategory.work,
          bool done = false}) =>
      TaskItem(
        id: newId(),
        title: t(key),
        due: dueDays == null ? null : _at(dueDays, 18),
        urgent: urgent,
        important: important,
        priority: p,
        estimateMinutes: est,
        assignee: assignee,
        goalId: goalId,
        category: cat,
        done: done,
        completedAt: done ? _at(-1, 16) : null,
      );

  Habit _habit(String key, HabitIcon icon, int target, {int streakDays = 0, int todayCount = 0}) {
    final c = <String, int>{};
    for (var i = 1; i <= streakDays; i++) {
      c[Habit.dayKey(_at(-i, 0))] = target;
    }
    // A few older scattered completions for the analytics chart.
    for (final i in [streakDays + 2, streakDays + 3, streakDays + 5]) {
      c[Habit.dayKey(_at(-i, 0))] = target;
    }
    if (todayCount > 0) c[Habit.dayKey(now)] = todayCount;
    return Habit(id: newId(), name: t(key), icon: icon, target: target, completions: c);
  }

  static const _office = EventLocation(name: 'Office', latitude: 43.8336, longitude: 87.5949);
  static const _clinic = EventLocation(name: 'Clinic', latitude: 43.7969, longitude: 87.6326);

  DemoSeed build(UserRole role) {
    final s = _build(role);
    // Today's planner page: the first open task becomes priority #1.
    final firstTask = s.tasks.where((x) => !x.done).firstOrNull;
    final journal = DayJournal(
      id: Habit.dayKey(now),
      priorities: [
        if (firstTask != null) PlannerItem(text: firstTask.title),
        PlannerItem(text: t('prioCall'), done: true),
        PlannerItem(text: t('prioPlan')),
      ],
      gratitude: [t('gratHealth'), t('gratFamily')],
      notes: t('notesDemo'),
      updatedAt: now,
    );
    return DemoSeed(s.events, s.tasks, s.goals, s.habits, s.calendars, [journal]);
  }

  DemoSeed _build(UserRole role) {
    final habits = [
      _habit('water', HabitIcon.water, 8, streakDays: 4, todayCount: 3),
      _habit('exercise', HabitIcon.exercise, 1, streakDays: 2),
      _habit(role == UserRole.student ? 'study' : 'reading', role == UserRole.student ? HabitIcon.study : HabitIcon.reading, 1,
          streakDays: 6),
    ];
    final familyCal = SharedCalendar(
      id: newId(),
      name: t('family2'),
      kind: SharedCalendarKind.family,
      colorIndex: 2,
      members: const [
        CalendarMember(name: 'Dilnur', role: CalendarRole.editor),
        CalendarMember(name: 'Arslan', role: CalendarRole.viewer),
      ],
    );
    final common = <CalendarEvent>[
      _ev('family', _nextWeekday(DateTime.saturday, 19), 90, cat: EventCategory.family, calendarId: familyCal.id),
      _ev('exercise', _at(0, 7), 30, cat: EventCategory.health, rule: RecurrenceRule.daily),
    ];

    switch (role) {
      case UserRole.manager:
        final team = SharedCalendar(
          id: newId(),
          name: t('team'),
          kind: SharedCalendarKind.department,
          colorIndex: 0,
          members: const [
            CalendarMember(name: 'Aynur', role: CalendarRole.editor),
            CalendarMember(name: 'Mehmet', role: CalendarRole.editor),
            CalendarMember(name: 'Sarah', role: CalendarRole.viewer),
          ],
        );
        final launch = Goal(
          id: newId(),
          title: t('launch'),
          category: EventCategory.work,
          targetDate: _at(45, 0),
          milestones: [
            Milestone(id: newId(), title: t('msDesign'), due: _at(-5, 0), done: true),
            Milestone(id: newId(), title: t('msBeta'), due: _at(14, 0)),
            Milestone(id: newId(), title: t('msStore'), due: _at(45, 0)),
          ],
        );
        final hiring = Goal(
          id: newId(),
          title: t('hiring'),
          category: EventCategory.work,
          targetDate: _at(30, 0),
          milestones: [
            Milestone(id: newId(), title: t('msDesign'), due: _at(7, 0)),
          ],
        );
        return DemoSeed(
          [
            ...common,
            _ev('standup', _at(0, 9), 15, kind: ReminderKind.meeting, rule: RecurrenceRule.weekdaysOnly, calendarId: team.id),
            _ev('oneOnOne', _at(0, 11), 30, kind: ReminderKind.meeting),
            _ev('client', _at(0, 14), 60, kind: ReminderKind.meeting, location: _office),
            _ev('budget', _at(0, 14, 30), 60, kind: ReminderKind.meeting, calendarId: team.id),
            _ev('board', _nextWeekday(DateTime.thursday, 10), 120, kind: ReminderKind.meeting),
          ],
          [
            _task('report', dueDays: 2, urgent: true, important: true, p: TaskPriority.high, assignee: 'Aynur', goalId: launch.id),
            _task('reviewDesign', dueDays: 1, urgent: true, assignee: 'Mehmet', goalId: launch.id),
            _task('slides', dueDays: 3, important: true, p: TaskPriority.high, est: 90),
            _task('expenses', dueDays: 5, urgent: true, est: 20),
            _task('emails', est: 30, done: true),
          ],
          [launch, hiring],
          habits,
          [team, familyCal],
        );
      case UserRole.employee:
        final cert = Goal(
          id: newId(),
          title: t('certif'),
          category: EventCategory.study,
          targetDate: _at(60, 0),
          milestones: [
            Milestone(id: newId(), title: t('msCourse'), due: _at(20, 0)),
            Milestone(id: newId(), title: t('msExam'), due: _at(60, 0)),
          ],
        );
        return DemoSeed(
          [
            ...common,
            _ev('standup', _at(0, 9, 30), 15, kind: ReminderKind.meeting, rule: RecurrenceRule.weekdaysOnly),
            _ev('clientCall', _at(0, 15), 45, kind: ReminderKind.meeting, location: _office),
            _ev('dentist', _at(1, 18), 45, cat: EventCategory.health, location: _clinic, reminders: const [60]),
            _ev('rent', DateTime(now.year, now.month + 1, 1, 9), 15,
                cat: EventCategory.personal, kind: ReminderKind.bill, rule: RecurrenceRule.monthly),
          ],
          [
            _task('fixBug', dueDays: 1, urgent: true, important: true, p: TaskPriority.critical, est: 120),
            _task('slides', dueDays: 4, important: true, est: 60),
            _task('emails', urgent: true, est: 30),
            _task('expenses', dueDays: 6, est: 20),
            _task('msCourse', important: true, goalId: cert.id, cat: EventCategory.study, est: 60),
          ],
          [cert],
          habits,
          [familyCal],
        );
      case UserRole.teacher:
        final classCal = SharedCalendar(
          id: newId(),
          name: t('classCal'),
          kind: SharedCalendarKind.classroom,
          colorIndex: 1,
          members: const [
            CalendarMember(name: 'Parents 7A (24)', role: CalendarRole.viewer),
            CalendarMember(name: 'Ms. Gülnar', role: CalendarRole.editor),
          ],
        );
        RecurrenceRule days(List<int> d) => RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: d);
        final term = Goal(
          id: newId(),
          title: t('curriculum'),
          category: EventCategory.study,
          targetDate: _at(40, 0),
          milestones: [
            Milestone(id: newId(), title: t('prepSlides'), due: _at(-3, 0), done: true),
            Milestone(id: newId(), title: t('midterm7'), due: _at(9, 0)),
          ],
        );
        return DemoSeed(
          [
            ...common,
            _ev('math7', _nextWeekday(DateTime.monday, 8), 45, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([1, 3])),
            _ev('phys8', _nextWeekday(DateTime.tuesday, 9), 45, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([2, 4])),
            _ev('math9', _nextWeekday(DateTime.monday, 10), 45, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([1, 5])),
            _ev('lab', _nextWeekday(DateTime.wednesday, 11), 90, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([3])),
            _ev('parents', _nextWeekday(DateTime.friday, 17), 60, kind: ReminderKind.meeting, calendarId: classCal.id),
            _ev('midterm7', _at(9, 8), 90, cat: EventCategory.study, kind: ReminderKind.exam, calendarId: classCal.id),
          ],
          [
            _task('prepSlides', dueDays: 1, urgent: true, important: true, cat: EventCategory.study, goalId: term.id),
            _task('worksheets', dueDays: 1, urgent: true, est: 15, cat: EventCategory.study),
            _task('grade', dueDays: 2, important: true, est: 90, cat: EventCategory.study, goalId: term.id),
          ],
          [term],
          habits,
          [classCal, familyCal],
        );
      case UserRole.student:
        RecurrenceRule days(List<int> d) => RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: d);
        final ielts = Goal(
          id: newId(),
          title: t('ielts'),
          category: EventCategory.study,
          targetDate: _at(90, 0),
          milestones: [
            Milestone(id: newId(), title: t('msVocab'), due: _at(-2, 0), done: true),
            Milestone(id: newId(), title: t('msMock'), due: _at(30, 0)),
            Milestone(id: newId(), title: t('msReal'), due: _at(90, 0)),
          ],
        );
        final group = SharedCalendar(
          id: newId(),
          name: t('groupCal'),
          kind: SharedCalendarKind.classroom,
          myRole: CalendarRole.editor,
          colorIndex: 1,
          members: const [
            CalendarMember(name: 'Elif', role: CalendarRole.owner),
            CalendarMember(name: 'Murat', role: CalendarRole.editor),
          ],
        );
        return DemoSeed(
          [
            ...common,
            _ev('calculus', _nextWeekday(DateTime.monday, 10), 90, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([1, 3])),
            _ev('history', _nextWeekday(DateTime.tuesday, 13), 90, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([2, 4])),
            _ev('programming', _nextWeekday(DateTime.friday, 9), 120, cat: EventCategory.study, kind: ReminderKind.classPeriod, rule: days([5])),
            _ev('calcExam', _at(6, 9), 120, cat: EventCategory.study, kind: ReminderKind.exam, reminders: const [60, 24 * 60]),
            _ev('mockTest', _at(12, 14), 180, cat: EventCategory.study, kind: ReminderKind.exam, calendarId: group.id),
          ],
          [
            _task('essay', dueDays: 3, urgent: true, important: true, p: TaskPriority.high, est: 120, cat: EventCategory.study),
            _task('problemSet', dueDays: 2, important: true, est: 90, cat: EventCategory.study),
            _task('msVocab', important: true, goalId: ielts.id, cat: EventCategory.study, est: 30, done: true),
            _task('mockTest', dueDays: 10, important: true, goalId: ielts.id, cat: EventCategory.study, est: 60),
          ],
          [ielts],
          habits,
          [group, familyCal],
        );
    }
  }
}
