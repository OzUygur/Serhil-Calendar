import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/habit.dart';
import '../../data/models/shared_calendar.dart';
import '../../data/models/task_item.dart';
import '../../data/repositories/providers.dart';
import '../calendar/views/agenda_view.dart';
import '../events/event_actions.dart';
import '../events/event_insight.dart';
import '../focus/focus_screen.dart';
import '../goals/goal_actions.dart';
import '../install/install_sheet.dart';
import '../habits/habit_widgets.dart';
import '../planner/planner_screen.dart';
import '../planner/planner_widgets.dart';
import '../prayer/prayer_screen.dart';
import '../shell/home_shell.dart';
import '../tasks/task_actions.dart';

/// Role-tailored daily dashboard.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.watch(clockProvider)();
    final settings = ref.watch(settingsProvider);
    final hijri = ref.watch(hijriServiceProvider);
    final today = ref.watch(dayOccurrencesProvider(now));
    final next = today.where((o) => !o.event.allDay && o.end.isAfter(now)).firstOrNull;
    final greeting = now.hour < 12 ? l.greetingMorning : (now.hour < 18 ? l.greetingAfternoon : l.greetingEvening);

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(greeting, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          const InstallAppButton(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ActionChip(
              avatar: const Icon(Icons.person_outline, size: 18),
              label: Text(l.roleLabel(settings.role)),
              onPressed: () => _pickRole(context, ref),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
        children: [
          Text(dt.fullDate(now), style: Theme.of(context).textTheme.titleMedium),
          if (settings.showHijri)
            Text(hijri.format(now, context.lang), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          const NextPrayerChip(),
          const SizedBox(height: 12),
          DayProgressCard(
            day: now,
            onOpen: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DailyPlannerScreen())),
          ),
          if (next != null) ...[
            SectionHeader(l.nextUp, icon: Icons.upcoming_outlined),
            _NextUpCard(occurrence: next),
          ],
          if (settings.showDailyVerse) ...[const SizedBox(height: 12), VerseCard(day: now)],
          const SizedBox(height: 12),
          PrioritiesCard(day: now),
          SectionHeader(l.habitsToday, icon: Icons.track_changes),
          HabitRingsStrip(day: now),
          ...switch (settings.role) {
            UserRole.manager => _managerSections(context, ref, today),
            UserRole.employee => _employeeSections(context, ref),
            UserRole.teacher => _teacherSections(context, ref, today),
            UserRole.student => _studentSections(context, ref, today),
          },
          SectionHeader(l.todayAgenda, icon: Icons.view_agenda_outlined),
          if (today.isEmpty) EmptyState(icon: Icons.event_available, message: l.noEvents),
          for (final o in today) EventListTile(occurrence: o),
        ],
      ),
    );
  }

  Future<void> _pickRole(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final role = await showModalBottomSheet<UserRole>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final r in UserRole.values)
            ListTile(
              leading: Icon(roleIcon(r)),
              title: Text(l.roleLabel(r)),
              subtitle: Text(l.roleDescription(r)),
              onTap: () => Navigator.pop(c, r),
            ),
        ]),
      ),
    );
    if (role != null) ref.read(settingsProvider.notifier).update((s) => s.copyWith(role: role));
  }

  // ---- Manager -----------------------------------------------------------------
  List<Widget> _managerSections(BuildContext context, WidgetRef ref, List<EventOccurrence> today) {
    final l = context.l10n;
    final groups = ref.watch(conflictDetectorProvider).conflictGroups(today);
    final goals = ref.watch(goalsProvider).where((g) => g.category == EventCategory.work).toList();
    final delegated = ref.watch(tasksProvider).where((t) => t.assignee != null && !t.done).toList();
    final byPerson = <String, List<TaskItem>>{};
    for (final t in delegated) {
      (byPerson[t.assignee!] ??= []).add(t);
    }
    final maxLoad = byPerson.values.fold<int>(1, (m, v) => v.length > m ? v.length : m);
    return [
      if (groups.isNotEmpty) ...[
        const SizedBox(height: 12),
        Card(
          color: Brand.weekend.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.warning_amber_rounded, color: Brand.weekend),
                const SizedBox(width: 8),
                Expanded(child: Text(l.conflictsToday(groups.length), style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(children: [
                    Expanded(child: Text(g.map((o) => '${o.event.title} ${DateText.of(context).time(o.start)}').join('  ·  '))),
                    TextButton(onPressed: () => _resolveConflict(context, ref, g), child: Text(l.resolve)),
                  ]),
                ),
            ]),
          ),
        ),
      ],
      SectionHeader(l.teamMilestones, icon: Icons.timeline),
      for (final g in goals) GoalCard(goal: g),
      if (byPerson.isNotEmpty) ...[
        SectionHeader(l.teamLoad, icon: Icons.groups_outlined),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              for (final e in byPerson.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    CircleAvatar(radius: 14, child: Text(e.key.characters.first)),
                    const SizedBox(width: 10),
                    SizedBox(width: 72, child: Text(e.key, overflow: TextOverflow.ellipsis)),
                    Expanded(child: ProgressBar(value: e.value.length / maxLoad, color: Theme.of(context).colorScheme.primary)),
                    const SizedBox(width: 10),
                    Text('${e.value.length}'),
                  ]),
                ),
            ]),
          ),
        ),
        SectionHeader(l.delegated, icon: Icons.assignment_ind_outlined),
        for (final t in delegated) TaskTile(task: t),
      ],
    ];
  }

  /// Keeps the earliest meeting and moves the others to the next free slot.
  void _resolveConflict(BuildContext context, WidgetRef ref, List<EventOccurrence> group) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.read(clockProvider)();
    final scheduler = ref.read(autoSchedulerProvider);
    final snapshot = [...ref.read(eventsProvider)];
    final moved = <String>[];
    for (final occ in group.skip(1)) {
      final from = occ.start.isAfter(now) ? occ.start : now;
      final busy = ref.read(occurrencesProvider((DateTime(from.year, from.month, from.day), from.add(const Duration(days: 7)))))
          .where((o) => o.key != occ.key)
          .toList();
      final slot = scheduler.freeBlocks(from, busy).where((b) => b.length >= occ.end.difference(occ.start)).firstOrNull;
      if (slot == null) continue;
      ref.read(eventsProvider.notifier).moveOccurrence(occ, slot.start, thisOnly: true);
      moved.add(l.conflictResolved(occ.event.title, '${dt.dayMonth(slot.start)} ${dt.time(slot.start)}'));
    }
    Haptics.success();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(moved.isEmpty ? l.noFreeSlot : moved.join('\n')),
      action: SnackBarAction(label: l.undo, onPressed: () => restoreEvents(ref, snapshot)),
    ));
  }

  // ---- Employee ------------------------------------------------------------------
  List<Widget> _employeeSections(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    final scheduler = ref.watch(autoSchedulerProvider);
    final open = ref.watch(tasksProvider).where((t) => !t.done).toList()
      ..sort((a, b) => scheduler.score(b, now).compareTo(scheduler.score(a, now)));
    return [
      SectionHeader(
        l.topPriorities,
        icon: Icons.priority_high,
        trailing: FilledButton.tonalIcon(
          icon: const Icon(Icons.timer_outlined, size: 18),
          label: Text(l.startFocus),
          onPressed: open.isEmpty
              ? null
              : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FocusScreen(taskId: open.first.id))),
        ),
      ),
      for (final t in open.take(3)) TaskTile(task: t),
      if (open.isNotEmpty)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: Text(l.autoSchedule),
            onPressed: () => runAutoSchedule(context, ref),
          ),
        ),
    ];
  }

  // ---- Teacher -------------------------------------------------------------------
  List<Widget> _teacherSections(BuildContext context, WidgetRef ref, List<EventOccurrence> today) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.watch(clockProvider)();
    final classes = today.where((o) => o.event.kind == ReminderKind.classPeriod).toList();
    final soon = ref.watch(occurrencesProvider((now, now.add(const Duration(days: 21)))));
    final exams = soon.where((o) => o.event.kind == ReminderKind.exam).toList();
    final prep = ref.watch(tasksProvider).where((t) => !t.done && t.category == EventCategory.study).toList()
      ..sort((a, b) => (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)));
    final classCals = ref.watch(calendarsProvider).where((c) => c.kind == SharedCalendarKind.classroom).map((c) => c.id).toSet();
    final classEvents = soon.where((o) => classCals.contains(o.event.calendarId)).take(3).toList();
    return [
      SectionHeader(l.classesToday, icon: Icons.menu_book_outlined),
      if (classes.isEmpty) Text(l.noClassesToday, style: Theme.of(context).textTheme.bodySmall),
      SizedBox(
        height: classes.isEmpty ? 0 : 92,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final c in classes)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: SizedBox(
                width: 150,
                child: Card(
                  color: context.categoryColor(c.event.category).withValues(alpha: 0.14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => showEventDetails(context, c),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(dt.timeRange(c.start, c.end), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(c.event.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
      SectionHeader(l.lessonPrep, icon: Icons.checklist),
      for (final t in prep.take(4)) TaskTile(task: t, dense: true),
      SectionHeader(l.examsGrading, icon: Icons.assignment_outlined),
      for (final e in exams) _CountdownRow(title: e.event.title, at: e.start, onTap: () => showEventDetails(context, e)),
      if (classEvents.isNotEmpty) ...[
        SectionHeader(l.classAnnouncements, icon: Icons.campaign_outlined),
        for (final o in classEvents) EventListTile(occurrence: o),
      ],
    ];
  }

  // ---- Student --------------------------------------------------------------------
  List<Widget> _studentSections(BuildContext context, WidgetRef ref, List<EventOccurrence> today) {
    final l = context.l10n;
    final now = ref.watch(clockProvider)();
    final soon = ref.watch(occurrencesProvider((now, now.add(const Duration(days: 30)))));
    final countdowns = <(String, DateTime, VoidCallback)>[
      for (final o in soon.where((o) => o.event.kind == ReminderKind.exam)) (o.event.title, o.start, () => showEventDetails(context, o)),
      for (final t in ref.watch(tasksProvider).where((t) => !t.done && t.due != null)) (t.title, t.due!, () => openTaskEditor(context, task: t)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    final habits = ref.watch(habitsProvider);
    final study = habits.where((h) => h.icon == HabitIcon.study).firstOrNull ?? habits.firstOrNull;
    final classes = today.where((o) => o.event.kind == ReminderKind.classPeriod).toList();
    return [
      SectionHeader(l.countdowns, icon: Icons.hourglass_bottom),
      for (final c in countdowns.take(5)) _CountdownRow(title: c.$1, at: c.$2, onTap: c.$3),
      if (study != null) ...[
        SectionHeader(l.studyStreak, icon: Icons.local_fire_department_outlined),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.local_fire_department, size: 34, color: Color(0xFFF08C00)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.streakDays(study.streak(now)), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  Text(study.name),
                ]),
              ),
              // Last 7 days as dots, oldest first in reading direction.
              Row(children: [
                for (var i = 6; i >= 0; i--)
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: study.doneOn(now.subtract(Duration(days: i))) ? Brand.lime : Theme.of(context).colorScheme.surfaceContainerHighest,
                    ),
                  ),
              ]),
            ]),
          ),
        ),
      ],
      SectionHeader(l.classesToday, icon: Icons.school_outlined),
      if (classes.isEmpty) Text(l.noClassesToday, style: Theme.of(context).textTheme.bodySmall),
      for (final c in classes) EventListTile(occurrence: c),
    ];
  }
}

IconData roleIcon(UserRole r) => switch (r) {
      UserRole.manager => Icons.business_center_outlined,
      UserRole.employee => Icons.badge_outlined,
      UserRole.teacher => Icons.co_present_outlined,
      UserRole.student => Icons.school_outlined,
    };

class _NextUpCard extends StatelessWidget {
  const _NextUpCard({required this.occurrence});
  final EventOccurrence occurrence;

  @override
  Widget build(BuildContext context) {
    final dt = DateText.of(context);
    final e = occurrence.event;
    final color = context.categoryColor(e.category);
    return Card(
      color: Color.alphaBlend(color.withValues(alpha: 0.12), Theme.of(context).cardTheme.color ?? Colors.white),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showEventDetails(context, occurrence),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(radius: 24, backgroundColor: color, child: Icon(kindIcon(e.kind), color: Colors.white)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                Text(dt.timeRange(occurrence.start, occurrence.end)),
                if (e.location != null) Text(e.location!.name, style: Theme.of(context).textTheme.bodySmall),
                EventInsightChips(occurrence: occurrence),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CountdownRow extends ConsumerWidget {
  const _CountdownRow({required this.title, required this.at, required this.onTap});
  final String title;
  final DateTime at;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.watch(clockProvider)();
    final days = DateTime(at.year, at.month, at.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final color = days <= 1 ? Brand.weekend : (days <= 3 ? CategoryColors.byIndex(3, Theme.of(context).brightness) : Brand.lime);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
            child: Text(days <= 0 ? '!' : '$days', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${dt.weekdayDayMonth(at)} · ${days <= 0 ? l.today : l.inDays(days)}'),
        ),
      ),
    );
  }
}
