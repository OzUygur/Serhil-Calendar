import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/common.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/task_item.dart';
import '../../data/repositories/providers.dart';
import '../focus/focus_screen.dart';

void rescheduleTask(BuildContext context, WidgetRef ref, TaskItem task, DateTime start) {
  final before = task;
  ref.read(tasksProvider.notifier).upsert(task.copyWith(scheduledStart: start));
  Haptics.success();
  final dt = DateText.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(context.l10n.movedTo('${dt.dayMonth(start)} ${dt.time(start)}')),
      action: SnackBarAction(label: context.l10n.undo, onPressed: () => ref.read(tasksProvider.notifier).upsert(before.copyWith())),
    ));
}

/// Runs the smart auto-scheduler and shows the proposed plan for approval.
Future<void> runAutoSchedule(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final dt = DateText.of(context);
  final now = ref.read(clockProvider)();
  final scheduler = ref.read(autoSchedulerProvider);
  final busy = ref.read(occurrencesProvider((now, now.add(Duration(days: scheduler.horizonDays + 1)))));
  // Already-scheduled tasks are busy time too.
  final scheduledTaskBusy = [
    for (final t in ref.read(tasksProvider))
      if (t.scheduledStart != null && !t.done)
        EventOccurrence(
          CalendarEvent(id: 'task-${t.id}', title: t.title, start: t.scheduledStart!, end: t.scheduledEnd!),
          t.scheduledStart!,
          t.scheduledEnd!,
        ),
  ];
  final plan = scheduler.plan(now: now, tasks: ref.read(tasksProvider), busy: [...busy, ...scheduledTaskBusy]);
  Haptics.tap();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.auto_awesome, color: Brand.lime),
            const SizedBox(width: 8),
            Text(l.autoScheduleTitle, style: Theme.of(c).textTheme.titleLarge),
          ]),
          const SizedBox(height: 6),
          Text(plan.placed.isEmpty ? l.autoScheduleEmpty : l.autoScheduleBody),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.45),
            child: ListView(shrinkWrap: true, children: [
              for (final s in plan.placed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: c.categoryColor(s.task.category).withValues(alpha: 0.18),
                    child: Icon(categoryIcon(s.task.category), color: c.categoryColor(s.task.category), size: 20),
                  ),
                  title: Text(s.task.title),
                  subtitle: Text('${dt.weekdayDayMonth(s.start)} · ${dt.timeRange(s.start, s.end)}'),
                ),
            ]),
          ),
          if (plan.unplaced.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                const Icon(Icons.info_outline, size: 18, color: Brand.weekend),
                const SizedBox(width: 6),
                Expanded(child: Text(l.unplacedTasks(plan.unplaced.length))),
              ]),
            ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel))),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.check),
                onPressed: plan.placed.isEmpty
                    ? null
                    : () {
                        // A task split into chunks keeps its first chunk as the scheduled start.
                        final firstChunk = <String, DateTime>{};
                        for (final s in plan.placed) {
                          firstChunk.putIfAbsent(s.task.id, () => s.start);
                        }
                        ref.read(tasksProvider.notifier).upsertAll([
                          for (final t in ref.read(tasksProvider))
                            if (firstChunk.containsKey(t.id)) t.copyWith(scheduledStart: firstChunk[t.id]),
                        ]);
                        Haptics.success();
                        Navigator.pop(c);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.planApplied)));
                      },
                label: Text(l.apply),
              ),
            ),
          ]),
        ]),
      ),
    ),
  );
}

/// Task row: swipe towards the end edge to complete, towards the start edge
/// to push to tomorrow. Directions mirror in RTL.
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task, this.dense = false});
  final TaskItem task;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final color = context.categoryColor(task.category);
    final now = ref.watch(clockProvider)();
    final scheme = Theme.of(context).colorScheme;
    final overdue = !task.done && task.due != null && task.due!.isBefore(now);
    final goal = task.goalId == null ? null : ref.watch(goalsProvider).where((g) => g.id == task.goalId).firstOrNull;

    final card = Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openTaskEditor(context, task: task),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: dense ? 2 : 6),
          child: Row(children: [
            Checkbox(
              value: task.done,
              shape: const CircleBorder(),
              activeColor: color,
              onChanged: (_) {
                ref.read(tasksProvider.notifier).toggleDone(task);
                if (task.done) {
                  Haptics.tap();
                } else {
                  Celebration.burst(context);
                }
              },
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    color: task.done ? scheme.onSurfaceVariant : null,
                  ),
                ),
                if (!dense) ...[
                  const SizedBox(height: 3),
                  Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    if (task.priority.index >= TaskPriority.high.index)
                      Pill(label: l.priorityLabel(task.priority), color: Brand.weekend, icon: Icons.flag),
                    if (task.due != null)
                      Pill(
                        label: overdue ? l.overdue : l.dueOn('${dt.dayMonth(task.due!)} ${dt.time(task.due!)}'),
                        color: overdue ? Brand.weekend : scheme.secondary,
                        icon: Icons.event,
                      ),
                    if (task.scheduledStart != null)
                      Pill(label: '${dt.dayMonth(task.scheduledStart!)} ${dt.time(task.scheduledStart!)}', color: Brand.lime, icon: Icons.schedule),
                    if (task.assignee != null) Pill(label: task.assignee!, color: scheme.primary, icon: Icons.person_outline),
                    if (goal != null) Pill(label: goal.title, color: color, icon: Icons.flag_outlined),
                    Text(l.minutesShort(task.estimateMinutes), style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                  ]),
                ],
              ]),
            ),
            if (!task.done)
              IconButton(
                tooltip: l.startFocus,
                icon: const Icon(Icons.timer_outlined),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FocusScreen(taskId: task.id))),
              ),
          ]),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('task-${task.id}-${task.done}'),
        background: _bg(Icons.check_circle_outline, l.swipeComplete, Brand.lime, AlignmentDirectional.centerStart),
        secondaryBackground: _bg(Icons.next_plan_outlined, l.swipeTomorrow, scheme.secondary, AlignmentDirectional.centerEnd),
        confirmDismiss: (dir) async {
          final notifier = ref.read(tasksProvider.notifier);
          if (dir == DismissDirection.startToEnd) {
            notifier.toggleDone(task);
            if (!task.done) Celebration.burst(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(task.done ? task.title : l.taskCompleted),
                action: SnackBarAction(label: l.undo, onPressed: () => notifier.upsert(task.copyWith())),
              ));
          } else {
            final base = task.due ?? now;
            final tomorrow = DateTime(now.year, now.month, now.day + 1, base.hour == 0 ? 18 : base.hour, base.minute);
            notifier.upsert(task.copyWith(
              due: tomorrow,
              scheduledStart: task.scheduledStart == null
                  ? null
                  : DateTime(now.year, now.month, now.day + 1, task.scheduledStart!.hour, task.scheduledStart!.minute),
            ));
            Haptics.drag();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(l.taskMovedTomorrow),
                action: SnackBarAction(label: l.undo, onPressed: () => notifier.upsert(task.copyWith())),
              ));
          }
          return false;
        },
        child: card,
      ),
    );
  }

  static Widget _bg(IconData icon, String label, Color color, AlignmentDirectional align) => Container(
        alignment: align,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(18)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color), const SizedBox(width: 6), Text(label)]),
      );
}

Future<void> openTaskEditor(BuildContext context, {TaskItem? task, String? goalId, String? presetTitle, DateTime? presetDue}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _TaskEditor(task: task, goalId: goalId, presetTitle: presetTitle, presetDue: presetDue),
    );

class _TaskEditor extends ConsumerStatefulWidget {
  const _TaskEditor({this.task, this.goalId, this.presetTitle, this.presetDue});
  final TaskItem? task;
  final String? goalId;
  final String? presetTitle;
  final DateTime? presetDue;

  @override
  ConsumerState<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends ConsumerState<_TaskEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.task?.title ?? widget.presetTitle ?? '');
  late final TextEditingController _notes = TextEditingController(text: widget.task?.notes ?? '');
  late final TextEditingController _assignee = TextEditingController(text: widget.task?.assignee ?? '');
  late DateTime? _due = widget.task?.due ?? widget.presetDue;
  late int _estimate = widget.task?.estimateMinutes ?? 30;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  late bool _important = widget.task?.important ?? false;
  late bool _urgent = widget.task?.urgent ?? false;
  late EventCategory _category = widget.task?.category ?? EventCategory.work;
  late String? _goalId = widget.task?.goalId ?? widget.goalId;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _assignee.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    final base = widget.task ?? TaskItem(id: newId(), title: '');
    final t = TaskItem(
      id: base.id,
      title: _title.text.trim(),
      notes: _notes.text.trim(),
      priority: _priority,
      important: _important,
      urgent: _urgent,
      due: _due,
      estimateMinutes: _estimate,
      scheduledStart: base.scheduledStart,
      goalId: _goalId,
      milestoneId: base.milestoneId,
      assignee: _assignee.text.trim().isEmpty ? null : _assignee.text.trim(),
      category: _category,
      done: base.done,
      completedAt: base.completedAt,
      focusSessions: base.focusSessions,
      createdAt: base.createdAt,
    );
    ref.read(tasksProvider.notifier).upsert(t);
    Haptics.success();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final goals = ref.watch(goalsProvider);
    final role = ref.watch(settingsProvider).role;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(children: [
            Expanded(child: Text(widget.task == null ? l.newTask : l.editTask, style: Theme.of(context).textTheme.titleLarge)),
            if (widget.task != null)
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  ref.read(tasksProvider.notifier).remove(widget.task!);
                  Navigator.pop(context);
                },
              ),
            if (widget.task?.scheduledStart != null)
              IconButton(
                tooltip: l.unschedule,
                icon: const Icon(Icons.event_busy_outlined),
                onPressed: () {
                  ref.read(tasksProvider.notifier).upsert(widget.task!.copyWith(clearSchedule: true));
                  Navigator.pop(context);
                },
              ),
            FilledButton(onPressed: _save, child: Text(l.save)),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _title, autofocus: widget.task == null, decoration: InputDecoration(hintText: l.title)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(_due == null ? l.noDueDate : '${dt.weekdayDayMonth(_due!)} ${dt.time(_due!)}'),
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(context: context, initialDate: _due ?? now, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 5));
              if (d == null || !context.mounted) return;
              final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_due ?? DateTime(2027, 1, 1, 18)));
              setState(() => _due = DateTime(d.year, d.month, d.day, t?.hour ?? 18, t?.minute ?? 0));
            },
          ),
          const SizedBox(height: 12),
          Text('${l.estimate}: ${l.minutesShort(_estimate)}', style: Theme.of(context).textTheme.labelLarge),
          Slider(
            value: _estimate.toDouble(),
            min: 5,
            max: 240,
            divisions: 47,
            label: l.minutesShort(_estimate),
            onChanged: (v) => setState(() => _estimate = v.round()),
          ),
          Text(l.priority, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          SegmentedButton<TaskPriority>(
            showSelectedIcon: false,
            segments: [for (final p in TaskPriority.values) ButtonSegment(value: p, label: Text(l.priorityLabel(p), style: const TextStyle(fontSize: 12)))],
            selected: {_priority},
            onSelectionChanged: (s) => setState(() => _priority = s.first),
          ),
          Row(children: [
            Expanded(child: CheckboxListTile(contentPadding: EdgeInsets.zero, title: Text(l.important), value: _important, onChanged: (v) => setState(() => _important = v!))),
            Expanded(child: CheckboxListTile(contentPadding: EdgeInsets.zero, title: Text(l.urgent), value: _urgent, onChanged: (v) => setState(() => _urgent = v!))),
          ]),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final c in EventCategory.values)
              ChoiceChip(
                avatar: Icon(categoryIcon(c), size: 16, color: context.categoryColor(c)),
                label: Text(l.categoryLabel(c)),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              ),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: goals.any((g) => g.id == _goalId) ? _goalId : null,
            decoration: InputDecoration(labelText: l.goal, prefixIcon: const Icon(Icons.flag_outlined)),
            items: [
              DropdownMenuItem(value: null, child: Text(l.noGoal)),
              for (final g in goals) DropdownMenuItem(value: g.id, child: Text(g.title, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() => _goalId = v),
          ),
          if (role == UserRole.manager || _assignee.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextField(controller: _assignee, decoration: InputDecoration(labelText: l.assignee, prefixIcon: const Icon(Icons.person_add_alt))),
          ],
          const SizedBox(height: 12),
          TextField(controller: _notes, minLines: 2, maxLines: 4, decoration: InputDecoration(hintText: l.notes)),
        ],
      ),
    );
  }
}
