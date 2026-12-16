// Renders key screens to PNG for visual review.
//
//   KALINDAR_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
//
// Images land in test/screenshots/. Skipped in normal test runs because
// font rasterisation differs between operating systems.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/app.dart';
import 'package:kalindar/data/models/app_settings.dart';
import 'package:kalindar/data/repositories/providers.dart';
import 'package:kalindar/features/insights/insights_screen.dart';
import 'package:kalindar/features/planner/planner_screen.dart';
import 'package:kalindar/features/quick_add/quick_add_sheet.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

final _enabled = Platform.environment.containsKey('KALINDAR_SCREENSHOTS');

class Shot {
  const Shot(this.name, this.role, this.lang, {this.tab = 0, this.view, this.theme = ThemeMode.light, this.action});
  final String name;
  final UserRole role;
  final String lang;
  final int tab;
  final CalendarViewType? view;
  final ThemeMode theme;
  final Future<void> Function(WidgetTester tester)? action;
}

final shots = <Shot>[
  const Shot('01_today_manager_en', UserRole.manager, 'en'),
  const Shot('02_today_student_ug', UserRole.student, 'ug'),
  const Shot('03_day_timeline_ug', UserRole.student, 'ug', tab: 1, view: CalendarViewType.day),
  const Shot('04_week_tr_dark', UserRole.employee, 'tr', tab: 1, view: CalendarViewType.week, theme: ThemeMode.dark),
  const Shot('05_timetable_teacher_en', UserRole.teacher, 'en', tab: 1, view: CalendarViewType.timetable),
  const Shot('06_month_ug', UserRole.teacher, 'ug', tab: 1, view: CalendarViewType.month),
  const Shot('07_year_ug', UserRole.student, 'ug', tab: 1, view: CalendarViewType.year),
  const Shot('08_tasks_matrix_en_dark', UserRole.employee, 'en', tab: 2, theme: ThemeMode.dark, action: _openMatrix),
  const Shot('09_goals_tr', UserRole.manager, 'tr', tab: 3),
  const Shot('10_insights_ug', UserRole.manager, 'ug', action: _openInsights),
  Shot('11_quick_add_ug', UserRole.student, 'ug', action: (t) => _quickAdd(t, 'ئەتە سائەت 3 تە دوختۇرغا بارىمەن')),
  Shot('12_quick_add_en', UserRole.employee, 'en', action: (t) => _quickAdd(t, 'I am going to the doctor tomorrow at 3 PM')),
  const Shot('13_agenda_en', UserRole.employee, 'en', tab: 1, view: CalendarViewType.agenda),
  const Shot('14_planner_ug', UserRole.student, 'ug', action: _openPlanner),
  const Shot('15_planner_tr_dark', UserRole.employee, 'tr', theme: ThemeMode.dark, action: _openPlannerScrolled),
];

Future<void> _openPlanner(WidgetTester tester) async {
  final ctx = tester.element(find.byType(NavigationBar));
  Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => const DailyPlannerScreen()));
  await tester.pumpAndSettle();
}

Future<void> _openPlannerScrolled(WidgetTester tester) async {
  await _openPlanner(tester);
  await tester.drag(find.byType(ListView).last, const Offset(0, -900));
  await tester.pumpAndSettle();
}

Future<void> _openInsights(WidgetTester tester) async {
  final ctx = tester.element(find.byType(NavigationBar));
  Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => const InsightsScreen()));
  await tester.pumpAndSettle();
}

Future<void> _openMatrix(WidgetTester tester) async {
  await tester.tap(find.byType(Tab).at(1));
  await tester.pumpAndSettle();
}

Future<void> _quickAdd(WidgetTester tester, String text) async {
  final ctx = tester.element(find.byType(NavigationBar));
  showQuickAdd(ctx);
  await tester.pumpAndSettle();
  await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), text);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  for (final s in shots) {
    testWidgets(s.name, skip: !_enabled, (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      debugDisableShadows = false; // real elevation instead of test outlines
      await tester.pumpWidget(testApp(seededStore(role: s.role, lang: s.lang, theme: s.theme)));
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() => precacheImage(const AssetImage('assets/brand/logo_mark.png'), tester.element(find.byType(NavigationBar))));
      final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
      container.read(navIndexProvider.notifier).set(s.tab);
      if (s.view != null) container.read(calendarViewProvider.notifier).set(s.view!);
      await tester.pumpAndSettle();
      if (s.action != null) await s.action!(tester);
      await tester.pump(const Duration(seconds: 1));
      await expectLater(find.byType(KalindarApp), matchesGoldenFile('screenshots/${s.name}.png'));
      debugDisableShadows = true;
    });
  }
}
