import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/widgets/common.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/providers.dart';
import '../calendar/views/year_view.dart';
import '../habits/habit_widgets.dart';
import '../shell/home_shell.dart';
import 'goal_actions.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final goals = [...ref.watch(goalsProvider)]
      ..sort((a, b) => (a.targetDate ?? DateTime(9999)).compareTo(b.targetDate ?? DateTime(9999)));
    final role = ref.watch(settingsProvider).role;
    final today = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(role == UserRole.manager ? l.projects : l.navGoals, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l.yearPlanner,
            icon: const Icon(Icons.calendar_view_month_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => Scaffold(appBar: AppBar(title: Text(l.yearPlanner)), body: const YearView()),
            )),
          ),
          IconButton(tooltip: l.newGoal, icon: const Icon(Icons.add), onPressed: () => openGoalEditor(context)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          SectionHeader(l.habitsToday, icon: Icons.track_changes),
          HabitRingsStrip(day: today),
          SectionHeader(role == UserRole.manager ? l.projects : l.navGoals, icon: Icons.flag_outlined),
          if (goals.isEmpty) EmptyState(icon: Icons.flag_outlined, message: l.noGoals),
          for (final g in goals) GoalCard(goal: g),
        ],
      ),
    );
  }
}
