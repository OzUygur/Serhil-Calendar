import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';
import '../../core/l10n/labels.dart';
import '../../core/utils/haptics.dart';
import '../../data/repositories/providers.dart';
import '../account/account_screen.dart';
import '../calendar/calendar_screen.dart';
import '../calendar/views/year_view.dart';
import '../focus/focus_screen.dart';
import '../goals/goals_screen.dart';
import '../insights/insights_screen.dart';
import '../integrations/integrations_screen.dart';
import '../planner/planner_screen.dart';
import '../prayer/prayer_screen.dart';
import '../quick_add/quick_add_sheet.dart';
import '../settings/settings_screen.dart';
import '../shared/shared_calendars_screen.dart';
import '../tasks/tasks_screen.dart';
import '../today/today_screen.dart';

final shellScaffoldKey = GlobalKey<ScaffoldState>();

/// Opens the shell drawer from any tab's app bar.
class ShellMenuButton extends StatelessWidget {
  const ShellMenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.l10n.menu,
        icon: const Icon(Icons.menu),
        onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
      );
}

/// Bottom navigation + thumb-friendly FAB (tap: quick add, long-press: voice).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const _screens = [TodayScreen(), CalendarScreen(), TasksScreen(), GoalsScreen(), InsightsScreen()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final index = ref.watch(navIndexProvider);
    return Scaffold(
      key: shellScaffoldKey,
      drawer: const _AppDrawer(),
      body: IndexedStack(index: index, children: _screens),
      floatingActionButton: GestureDetector(
        onLongPress: () {
          Haptics.heavy();
          showQuickAdd(context, startWithVoice: true);
        },
        child: FloatingActionButton.large(
          tooltip: l.quickAdd,
          onPressed: () {
            Haptics.tap();
            showQuickAdd(context);
          },
          child: const Icon(Icons.add, size: 34),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          Haptics.tap();
          ref.read(navIndexProvider.notifier).set(i);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.wb_sunny_outlined), selectedIcon: const Icon(Icons.wb_sunny), label: l.navToday),
          NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: l.navCalendar),
          NavigationDestination(icon: const Icon(Icons.task_alt_outlined), selectedIcon: const Icon(Icons.task_alt), label: l.navTasks),
          NavigationDestination(icon: const Icon(Icons.flag_outlined), selectedIcon: const Icon(Icons.flag), label: l.navGoals),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights), label: l.navInsights),
        ],
      ),
    );
  }
}

class _AppDrawer extends ConsumerWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final role = ref.watch(settingsProvider).role;
    void push(Widget w) {
      Navigator.pop(context);
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));
    }

    return NavigationDrawer(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 16, 12),
          child: Row(children: [
            const BrandLogo(size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.appTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                Text(l.roleLabel(role), style: Theme.of(context).textTheme.labelMedium),
              ]),
            ),
          ]),
        ),
        const Divider(indent: 28, endIndent: 28),
        _item(context, Icons.edit_note_rounded, l.dailyPlanner, () => push(const DailyPlannerScreen())),
        _item(context, Icons.mosque_outlined, l.prayerTimes, () => push(const PrayerScreen())),
        _item(context, Icons.timer_outlined, l.focusTimer, () => push(const FocusScreen())),
        _item(context, Icons.calendar_view_month_outlined, l.yearPlanner,
            () => push(Scaffold(appBar: AppBar(title: Text(l.yearPlanner)), body: const YearView()))),
        _item(context, Icons.groups_outlined, l.sharedCalendars, () => push(const SharedCalendarsScreen())),
        _item(context, Icons.hub_outlined, l.integrations, () => push(const IntegrationsScreen())),
        const Divider(indent: 28, endIndent: 28),
        _item(context, ref.watch(accountProvider) == null ? Icons.cloud_off_outlined : Icons.cloud_done_outlined, l.account,
            () => push(const AccountScreen())),
        _item(context, Icons.settings_outlined, l.settings, () => push(const SettingsScreen())),
      ],
    );
  }

  Widget _item(BuildContext context, IconData icon, String label, VoidCallback onTap) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 28),
        leading: Icon(icon),
        title: Text(label),
        onTap: onTap,
      );
}
