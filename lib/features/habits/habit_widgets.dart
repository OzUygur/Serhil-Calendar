import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/models/habit.dart';
import '../../data/repositories/providers.dart';

/// Interactive daily habit rings: tap to check in, long-press to undo.
class HabitRingsStrip extends ConsumerWidget {
  const HabitRingsStrip({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final today = ref.watch(clockProvider)();
    final l = context.l10n;
    final brightness = Theme.of(context).brightness;
    return SizedBox(
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (var i = 0; i < habits.length; i++)
            _HabitRing(
              habit: habits[i],
              day: day,
              color: CategoryColors.byIndex(i + 2, brightness),
              streak: habits[i].streak(today),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(children: [
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => showHabitEditor(context, ref),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 2),
                  ),
                  child: const Icon(Icons.add),
                ),
              ),
              const SizedBox(height: 6),
              Text(l.newHabit, style: Theme.of(context).textTheme.labelSmall),
            ]),
          ),
        ],
      ),
    );
  }
}

class _HabitRing extends ConsumerWidget {
  const _HabitRing({required this.habit, required this.day, required this.color, required this.streak});
  final Habit habit;
  final DateTime day;
  final Color color;
  final int streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = habit.progressOn(day);
    final done = habit.doneOn(day);
    final l = context.l10n;
    return Semantics(
      button: true,
      label: '${habit.name} ${habit.countOn(day)}/${habit.target}',
      child: GestureDetector(
        onTap: () {
          if (done) return;
          final next = habit.checkIn(day);
          ref.read(habitsProvider.notifier).upsert(next);
          next.doneOn(day) ? Haptics.success() : Haptics.tap();
        },
        onLongPress: () {
          ref.read(habitsProvider.notifier).upsert(habit.checkIn(day, delta: -1));
          Haptics.drag();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(
            width: 68,
            child: Column(children: [
              ProgressRing(
                progress: progress,
                color: color,
                child: done
                    ? Icon(Icons.check_rounded, color: color)
                    : Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(habitIcon(habit.icon), size: 18, color: color),
                        if (habit.target > 1)
                          Text('${habit.countOn(day)}/${habit.target}', style: const TextStyle(fontSize: 9)),
                      ]),
              ),
              const SizedBox(height: 4),
              Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall),
              if (streak > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.local_fire_department, size: 11, color: Color(0xFFF08C00)),
                  Flexible(child: Text(l.streakDays(streak), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9))),
                ]),
            ]),
          ),
        ),
      ),
    );
  }
}

Future<void> showHabitEditor(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final name = TextEditingController();
  var target = 1;
  var icon = HabitIcon.custom;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(c).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.newHabit, style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: name, autofocus: true, decoration: InputDecoration(hintText: l.habitName)),
          const SizedBox(height: 12),
          Wrap(spacing: 6, children: [
            for (final i in HabitIcon.values)
              ChoiceChip(label: Icon(habitIcon(i), size: 18), selected: icon == i, onSelected: (_) => setState(() => icon = i)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(l.dailyTarget)),
            IconButton(onPressed: target > 1 ? () => setState(() => target--) : null, icon: const Icon(Icons.remove)),
            Text('$target', style: Theme.of(c).textTheme.titleMedium),
            IconButton(onPressed: () => setState(() => target++), icon: const Icon(Icons.add)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                ref.read(habitsProvider.notifier).upsert(Habit(id: newId(), name: name.text.trim(), icon: icon, target: target));
                Navigator.pop(c);
              },
              child: Text(l.save),
            ),
          ),
        ]),
      ),
    ),
  );
}
