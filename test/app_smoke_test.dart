import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/data/models/app_settings.dart';
import 'package:kalindar/data/repositories/providers.dart';
import 'package:kalindar/features/tasks/task_actions.dart';
import 'package:kalindar/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(loadFonts);

  for (final (lang, dir) in [('ug', TextDirection.rtl), ('en', TextDirection.ltr), ('tr', TextDirection.ltr)]) {
    testWidgets('boots in $lang with $dir layout and localized nav', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final notifications = FakeNotifications();
      await tester.pumpWidget(testApp(seededStore(role: UserRole.student, lang: lang), notifications: notifications));
      await settle(tester);

      final ctx = tester.element(find.byType(NavigationBar));
      expect(Directionality.of(ctx), dir);
      final l = AppLocalizations.of(ctx);
      expect(find.text(l.navCalendar), findsOneWidget);
      expect(find.text(l.navTasks), findsOneWidget);
      // Background jobs planned reminders for the seeded week.
      await tester.pump(const Duration(seconds: 1));
      expect(notifications.scheduled, isNotEmpty);
    });
  }

  testWidgets('launch animation plays over the app, then gets out of the way', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(seededStore(role: UserRole.student, lang: 'tr'), splash: true));
    await tester.pump(const Duration(milliseconds: 1200));
    final l = AppLocalizations.of(tester.element(find.byType(NavigationBar)));
    expect(find.text(l.appTagline), findsOneWidget, reason: 'splash shows the name and tagline');
    await tester.pump(const Duration(milliseconds: 1200));
    await settle(tester);
    expect(find.text(l.appTagline), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('daily card switches between verse, math, science and English', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(seededStore(role: UserRole.student, lang: 'en')));
    await settle(tester);
    final l = AppLocalizations.of(tester.element(find.byType(NavigationBar)));
    await tester.scrollUntilVisible(find.text(l.insightMath), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text(l.insightMath));
    await settle(tester);
    expect(find.textContaining('='), findsWidgets);
    await tester.tap(find.text(l.insightScience));
    await settle(tester);
    await tester.tap(find.text(l.insightEnglish));
    await settle(tester);
    expect(find.text(l.wordSynonyms), findsOneWidget);
    expect(find.text(l.wordAntonyms), findsOneWidget);
    await tester.tap(find.text(l.anotherVerse));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every calendar view renders without errors (Uyghur RTL)', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(seededStore(role: UserRole.teacher, lang: 'ug')));
    await settle(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
    container.read(navIndexProvider.notifier).set(1);
    for (final v in CalendarViewType.values) {
      container.read(calendarViewProvider.notifier).set(v);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$v');
    }
    for (var i = 2; i < 4; i++) {
      container.read(navIndexProvider.notifier).set(i);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'tab $i');
    }
  });

  testWidgets('swipe a task towards the end edge to complete it', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(seededStore(role: UserRole.employee, lang: 'en')));
    await settle(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
    container.read(navIndexProvider.notifier).set(2);
    await settle(tester);

    final firstOpen = find.byType(TaskTile).first;
    final title = (tester.widget<TaskTile>(firstOpen)).task.title;
    await tester.drag(firstOpen, const Offset(500, 0));
    await settle(tester);
    final task = container.read(tasksProvider).firstWhere((t) => t.title == title);
    expect(task.done, isTrue);
  });

  testWidgets('the add button sits in the middle of the bottom bar and opens quick add', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(seededStore(role: UserRole.employee, lang: 'en')));
    await settle(tester);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations, hasLength(5));
    final l = AppLocalizations.of(tester.element(find.byType(NavigationBar)));
    final add = find.descendant(of: find.byType(NavigationBar), matching: find.text(l.add));
    final barBox = tester.getRect(find.byType(NavigationBar));
    expect((tester.getCenter(add).dx - barBox.center.dx).abs(), lessThan(2));
    await tester.tap(add);
    await settle(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    // The tab did not change.
    final container = ProviderScope.containerOf(tester.element(find.byType(NavigationBar)));
    expect(container.read(navIndexProvider), 0);
  });
}
