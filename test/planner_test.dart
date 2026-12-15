import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/data/models/app_settings.dart';
import 'package:kalindar/data/models/day_journal.dart';
import 'package:kalindar/data/models/habit.dart';
import 'package:kalindar/data/repositories/providers.dart';
import 'package:kalindar/data/store/json_store.dart';
import 'package:kalindar/features/planner/daily_facts.dart';
import 'package:kalindar/features/planner/daily_verses.dart';
import 'package:kalindar/services/backup_service.dart';

import 'helpers.dart';

void main() {
  ProviderContainer container(JsonStore store) => ProviderContainer(overrides: [
        jsonStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(() => testNow),
      ]);

  test('journal round-trips and day key is the id', () {
    final j = DayJournal(
      id: Habit.dayKey(testNow),
      priorities: const [PlannerItem(text: 'A', done: true), PlannerItem(text: ''), PlannerItem(text: 'B')],
      gratitude: const ['x'],
      notes: 'n',
    );
    final back = DayJournal.fromJson(j.toJson());
    expect(back.id, '2026-12-15');
    expect(back.activePriorities.map((p) => p.text), ['A', 'B']);
    expect(back.priorities.first.done, isTrue);
    expect(DayJournal.empty('2026-12-15').isEmpty, isTrue);
  });

  test('day progress counts priorities, tasks and partial habits', () {
    final c = container(seededStore(role: UserRole.employee, lang: 'en'));
    addTearDown(c.dispose);
    final before = c.read(dayProgressProvider(testNow));
    expect(before.total, greaterThan(3));
    // Ticking the remaining priorities raises progress.
    c.read(journalProvider.notifier).edit(testNow, (j) => j.copyWith(
          priorities: [for (final p in j.priorities) p.copyWith(done: true)],
        ));
    final after = c.read(dayProgressProvider(testNow));
    expect(after.done, greaterThan(before.done));
    expect(after.fraction, inInclusiveRange(0, 1));
  });

  test('verse of the day rotates and is translated', () {
    final a = verseFor(DateTime(2027, 1, 1));
    final b = verseFor(DateTime(2027, 1, 2));
    expect(identical(a, b), isFalse);
    for (final v in dailyVerses) {
      for (final lang in ['ug', 'tr', 'en']) {
        expect(v.meaningIn(lang), isNotEmpty);
        expect(v.titleIn(lang), isNotEmpty);
        expect(v.sourceIn(lang), isNotEmpty);
      }
    }
  });

  test('math formulas and science facts rotate and are fully translated', () {
    for (final list in [mathFacts, scienceFacts]) {
      expect(list, hasLength(7));
      expect(identical(factFor(list, DateTime(2027, 1, 1)), factFor(list, DateTime(2027, 1, 2))), isFalse);
      expect(identical(factFor(list, DateTime(2027, 1, 1), offset: 1), factFor(list, DateTime(2027, 1, 2))), isTrue);
      for (final f in list) {
        expect(f.formula, isNotEmpty);
        for (final lang in ['ug', 'tr', 'en']) {
          expect(f.title[lang], isNotEmpty, reason: '${f.formula} title $lang');
          expect(f.meaning[lang], isNotEmpty, reason: '${f.formula} meaning $lang');
        }
      }
    }
  });

  test('backup export → import into empty store restores everything; old backup never wins', () async {
    final src = seededStore(role: UserRole.student, lang: 'ug');
    final json = BackupService(src).export(now: testNow);
    final dst = MemoryJsonStore();
    final n = await BackupService(dst).import(json);
    expect(n, greaterThan(10));
    for (final col in HiveJsonStore.collections) {
      expect(dst.readAll(col).length, src.readAll(col).length, reason: col);
    }
    // Edit after the backup, then re-import the old backup: the edit survives.
    final task = dst.readAll('tasks').first;
    await dst.put('tasks', task['id'] as String, {...task, 'title': 'newer', 'updatedAt': DateTime(2030).toIso8601String()});
    await BackupService(dst).import(json);
    expect(dst.readAll('tasks').firstWhere((t) => t['id'] == task['id'])['title'], 'newer');
    expect(() => BackupService(dst).import('{"hello":1}'), throwsFormatException);
  });
}
