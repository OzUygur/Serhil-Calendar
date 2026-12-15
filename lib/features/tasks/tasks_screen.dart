import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/models/task_item.dart';
import '../../data/repositories/providers.dart';
import '../shell/home_shell.dart';
import 'task_actions.dart';

/// Task list, Eisenhower matrix and completed tasks, plus the smart
/// auto-scheduler.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tasks = ref.watch(tasksProvider);
    final scheduler = ref.watch(autoSchedulerProvider);
    final now = ref.watch(clockProvider)();
    final open = tasks.where((t) => !t.done).toList()
      ..sort((a, b) => scheduler.score(b, now).compareTo(scheduler.score(a, now)));
    final done = tasks.where((t) => t.done).toList()
      ..sort((a, b) => (b.completedAt ?? b.updatedAt).compareTo(a.completedAt ?? a.updatedAt));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: const ShellMenuButton(),
          title: Text(l.navTasks, style: const TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.auto_awesome),
                label: Text(l.autoSchedule),
                onPressed: () => runAutoSchedule(context, ref),
              ),
            ),
          ],
          bottom: TabBar(tabs: [Tab(text: l.listTab), Tab(text: l.matrixTab), Tab(text: l.completedTab)]),
        ),
        body: TabBarView(children: [
          open.isEmpty
              ? EmptyState(icon: Icons.task_alt, message: l.noTasks)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  children: [for (final t in open) TaskTile(task: t)],
                ),
          EisenhowerMatrix(tasks: open),
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [for (final t in done) TaskTile(task: t, dense: true)],
          ),
        ]),
      ),
    );
  }
}

/// 2×2 urgent/important grid. Long-press a task and drop it on another
/// quadrant to re-classify it.
class EisenhowerMatrix extends ConsumerWidget {
  const EisenhowerMatrix({super.key, required this.tasks});
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget quadrant(EisenhowerQuadrant q, Color color) {
      final items = tasks.where((t) => t.quadrant == q).toList();
      final l = context.l10n;
      return DragTarget<TaskItem>(
        onWillAcceptWithDetails: (d) => d.data.quadrant != q,
        onAcceptWithDetails: (d) {
          ref.read(tasksProvider.notifier).upsert(d.data.withQuadrant(q));
          Haptics.success();
        },
        builder: (context, candidates, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: candidates.isEmpty ? 0.08 : 0.22),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.quadrantLabel(q), style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(l.quadrantSub(q), style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 6),
            Expanded(
              child: ListView(children: [
                for (final t in items)
                  LongPressDraggable<TaskItem>(
                    data: t,
                    onDragStarted: Haptics.drag,
                    feedback: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(padding: const EdgeInsets.all(10), child: Text(t.title)),
                    ),
                    child: InkWell(
                      onTap: () => openTaskEditor(context, task: t),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          Icon(Icons.drag_indicator, size: 14, color: color),
                          const SizedBox(width: 4),
                          Expanded(child: Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
      child: Column(children: [
        Expanded(child: Row(children: [
          Expanded(child: quadrant(EisenhowerQuadrant.doNow, Brand.weekend)),
          Expanded(child: quadrant(EisenhowerQuadrant.schedule, scheme.primary)),
        ])),
        Expanded(child: Row(children: [
          Expanded(child: quadrant(EisenhowerQuadrant.delegate, Brand.lime)),
          Expanded(child: quadrant(EisenhowerQuadrant.eliminate, scheme.outline)),
        ])),
      ]),
    );
  }
}
