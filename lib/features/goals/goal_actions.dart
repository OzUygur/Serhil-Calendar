import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/goal.dart';
import '../../data/models/task_item.dart';
import '../../data/repositories/providers.dart';
import '../tasks/task_actions.dart';

Future<void> openGoalEditor(BuildContext context, {Goal? goal}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _GoalEditor(goal: goal),
    );

Future<void> openGoalDetail(BuildContext context, String goalId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _GoalDetail(goalId: goalId),
    );

/// Turns the next open milestone into a task and lets the auto-scheduler
/// place it in the earliest free block before the milestone's due date.
Future<void> scheduleNextStep(BuildContext context, WidgetRef ref, Goal goal) async {
  final l = context.l10n;
  final dt = DateText.of(context);
  final ms = goal.nextMilestone;
  final now = ref.read(clockProvider)();
  final task = TaskItem(
    id: newId(),
    title: ms?.title ?? goal.title,
    goalId: goal.id,
    milestoneId: ms?.id,
    category: goal.category,
    important: true,
    due: ms?.due ?? goal.targetDate,
    estimateMinutes: 60,
  );
  final scheduler = ref.read(autoSchedulerProvider);
  final busy = ref.read(occurrencesProvider((now, now.add(Duration(days: scheduler.horizonDays + 1)))));
  final plan = scheduler.plan(now: now, tasks: [task], busy: busy);
  final placed = plan.placed.isEmpty ? task : task.copyWith(scheduledStart: plan.placed.first.start);
  ref.read(tasksProvider.notifier).upsert(placed);
  Haptics.success();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(placed.scheduledStart == null
        ? l.noFreeSlot
        : l.nextStepScheduled('${dt.weekdayDayMonth(placed.scheduledStart!)} ${dt.time(placed.scheduledStart!)}')),
  ));
}

class _GoalDetail extends ConsumerWidget {
  const _GoalDetail({required this.goalId});
  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalsProvider).where((g) => g.id == goalId).firstOrNull;
    if (goal == null) return const SizedBox.shrink();
    final l = context.l10n;
    final dt = DateText.of(context);
    final progress = ref.watch(goalProgressProvider(goalId));
    final tasks = ref.watch(tasksProvider).where((t) => t.goalId == goalId).toList();
    final color = context.categoryColor(goal.category);
    final now = ref.watch(clockProvider)();

    void toggleMilestone(Milestone m) {
      ref.read(goalsProvider.notifier).upsert(goal.copyWith(
            milestones: [for (final x in goal.milestones) x.id == m.id ? x.copyWith(done: !x.done) : x],
          ));
      Haptics.success();
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(children: [
            ProgressRing(progress: progress, color: color, size: 64, child: Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(goal.title, style: Theme.of(context).textTheme.titleLarge),
                if (goal.targetDate != null)
                  Text('${dt.fullDate(goal.targetDate!)} · ${l.daysLeft(goal.targetDate!.difference(now).inDays.clamp(0, 9999))}',
                      style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            IconButton(icon: const Icon(Icons.edit_outlined), tooltip: l.edit, onPressed: () => openGoalEditor(context, goal: goal)),
          ]),
          if (goal.description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(goal.description)),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.auto_awesome),
            label: Text(l.scheduleNextStep),
            onPressed: () => scheduleNextStep(context, ref, goal),
          ),
          SectionHeader(l.milestones, icon: Icons.flag_outlined),
          // Milestone timeline (mirrors in RTL).
          for (var i = 0; i < goal.milestones.length; i++)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 28,
                  child: Column(children: [
                    Expanded(child: Container(width: 2, color: i == 0 ? Colors.transparent : color.withValues(alpha: 0.4))),
                    GestureDetector(
                      onTap: () => toggleMilestone(goal.milestones[i]),
                      child: Icon(goal.milestones[i].done ? Icons.check_circle : Icons.radio_button_unchecked, color: color),
                    ),
                    Expanded(child: Container(width: 2, color: i == goal.milestones.length - 1 ? Colors.transparent : color.withValues(alpha: 0.4))),
                  ]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(goal.milestones[i].title,
                          style: TextStyle(fontWeight: FontWeight.w600, decoration: goal.milestones[i].done ? TextDecoration.lineThrough : null)),
                      if (goal.milestones[i].due != null)
                        Text(dt.weekdayDayMonth(goal.milestones[i].due!), style: Theme.of(context).textTheme.bodySmall),
                    ]),
                  ),
                ),
              ]),
            ),
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.addMilestone),
            onPressed: () async {
              final title = await _askText(context, l.milestoneTitle);
              if (title == null || title.isEmpty) return;
              ref.read(goalsProvider.notifier).upsert(goal.copyWith(milestones: [
                ...goal.milestones,
                Milestone(id: newId(), title: title, due: goal.targetDate),
              ]));
            },
          ),
          SectionHeader(l.linkedTasks, icon: Icons.checklist, trailing: IconButton(icon: const Icon(Icons.add), onPressed: () => openTaskEditor(context, goalId: goal.id))),
          for (final t in tasks) TaskTile(task: t, dense: true),
        ],
      ),
    );
  }
}

Future<String?> _askText(BuildContext context, String hint) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      content: TextField(controller: c, autofocus: true, decoration: InputDecoration(hintText: hint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(context.l10n.add)),
      ],
    ),
  );
}

class _GoalEditor extends ConsumerStatefulWidget {
  const _GoalEditor({this.goal});
  final Goal? goal;

  @override
  ConsumerState<_GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends ConsumerState<_GoalEditor> {
  late final _title = TextEditingController(text: widget.goal?.title ?? '');
  late final _desc = TextEditingController(text: widget.goal?.description ?? '');
  late DateTime? _target = widget.goal?.targetDate;
  late EventCategory _category = widget.goal?.category ?? EventCategory.personal;
  late final List<TextEditingController> _milestones = [
    for (final m in widget.goal?.milestones ?? const <Milestone>[]) TextEditingController(text: m.title),
    if (widget.goal == null) TextEditingController(),
  ];

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    for (final c in _milestones) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    final old = widget.goal?.milestones ?? const <Milestone>[];
    final ms = <Milestone>[];
    for (var i = 0; i < _milestones.length; i++) {
      final text = _milestones[i].text.trim();
      if (text.isEmpty) continue;
      ms.add(i < old.length ? old[i].copyWith(title: text) : Milestone(id: newId(), title: text, due: _target));
    }
    final goal = (widget.goal ?? Goal(id: newId(), title: '')).copyWith(
      title: _title.text.trim(),
      description: _desc.text.trim(),
      targetDate: _target,
      category: _category,
      milestones: ms,
    );
    ref.read(goalsProvider.notifier).upsert(goal);
    Haptics.success();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(children: [
            Expanded(child: Text(widget.goal == null ? l.newGoal : l.edit, style: Theme.of(context).textTheme.titleLarge)),
            if (widget.goal != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l.delete,
                onPressed: () {
                  ref.read(goalsProvider.notifier).remove(widget.goal!);
                  Navigator.pop(context);
                },
              ),
            FilledButton(onPressed: _save, child: Text(l.save)),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _title, autofocus: widget.goal == null, decoration: InputDecoration(hintText: l.goalTitle)),
          const SizedBox(height: 8),
          TextField(controller: _desc, decoration: InputDecoration(hintText: l.description)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.flag),
            label: Text(_target == null ? l.targetDate : dt.fullDate(_target!)),
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(context: context, initialDate: _target ?? now.add(const Duration(days: 30)), firstDate: now.subtract(const Duration(days: 365)), lastDate: DateTime(now.year + 10));
              if (d != null) setState(() => _target = d);
            },
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final c in EventCategory.values)
              ChoiceChip(label: Text(l.categoryLabel(c)), selected: _category == c, onSelected: (_) => setState(() => _category = c)),
          ]),
          SectionHeader(l.milestones),
          for (var i = 0; i < _milestones.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextField(
                controller: _milestones[i],
                decoration: InputDecoration(hintText: '${l.milestoneTitle} ${i + 1}', prefixIcon: const Icon(Icons.flag_outlined, size: 18)),
              ),
            ),
          TextButton.icon(
            onPressed: () => setState(() => _milestones.add(TextEditingController())),
            icon: const Icon(Icons.add),
            label: Text(l.addMilestone),
          ),
        ],
      ),
    );
  }
}

/// Goal card with progress bar.
class GoalCard extends ConsumerWidget {
  const GoalCard({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final progress = ref.watch(goalProgressProvider(goal.id));
    final color = context.categoryColor(goal.category);
    final next = goal.nextMilestone;
    final now = ref.watch(clockProvider)();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openGoalDetail(context, goal.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(categoryIcon(goal.category), color: color),
                const SizedBox(width: 10),
                Expanded(child: Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                if (goal.targetDate != null)
                  Pill(label: l.daysLeft(goal.targetDate!.difference(now).inDays.clamp(0, 9999)), color: Brand.lime, icon: Icons.hourglass_bottom),
              ]),
              const SizedBox(height: 12),
              ProgressBar(value: progress, color: color),
              const SizedBox(height: 6),
              Row(children: [
                Text(l.progressPercent((progress * 100).round()), style: Theme.of(context).textTheme.labelMedium),
                const Spacer(),
                if (next != null) ...[
                  const Icon(Icons.arrow_forward, size: 14),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${next.title}${next.due == null ? '' : ' · ${dt.dayMonth(next.due!)}'}',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
