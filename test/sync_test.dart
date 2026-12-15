import 'package:flutter_test/flutter_test.dart';
import 'package:kalindar/data/store/json_store.dart';
import 'package:kalindar/data/sync/sync_engine.dart';

class Device {
  Device(this.backend) : store = MemoryJsonStore() {
    ledger = SyncLedger(store);
  }
  final MemoryJsonStore store;
  final SyncBackend backend;
  late final SyncLedger ledger;

  Future<void> edit(String c, Map<String, dynamic> r) async {
    await store.put(c, r['id'] as String, r);
    await ledger.markDirty(c, [r['id'] as String]);
  }

  Future<SyncReport> sync() => SyncRunner(store, backend, ledger).run();
  Map<String, dynamic>? get(String c, String id) => store.readAll(c).where((r) => r['id'] == id).firstOrNull;
}

String at(int minute) => DateTime(2027, 1, 5, 10, minute).toIso8601String();

void main() {
  test('two devices on one account converge; outbox empties; LWW resolves conflicts', () async {
    final cloud = InMemorySyncBackend();
    final phone = Device(cloud);
    final tablet = Device(cloud);

    await phone.edit('tasks', {'id': 't1', 'title': 'Buy bread', 'updatedAt': at(1)});
    await phone.edit('journal', {'id': '2027-01-05', 'notes': 'from phone', 'updatedAt': at(1)});
    await phone.sync();
    expect(phone.ledger.hasPending, isFalse);

    final report = await tablet.sync();
    expect(report.remoteChanges, 2);
    expect(tablet.get('tasks', 't1')!['title'], 'Buy bread');

    // Both edit the same task offline; the later edit wins everywhere.
    await phone.edit('tasks', {'id': 't1', 'title': 'Buy bread (phone)', 'updatedAt': at(5)});
    await tablet.edit('tasks', {'id': 't1', 'title': 'Buy bread (tablet)', 'updatedAt': at(3)});
    await tablet.sync(); // pushes its older edit first
    await phone.sync(); // newer edit overwrites on the server
    await tablet.sync(); // tablet takes the newer copy
    expect(phone.get('tasks', 't1')!['title'], 'Buy bread (phone)');
    expect(tablet.get('tasks', 't1')!['title'], 'Buy bread (phone)');

    // Deletions travel as tombstones.
    await tablet.edit('tasks', {'id': 't1', 'title': 'Buy bread (phone)', 'deleted': true, 'updatedAt': at(9)});
    await tablet.sync();
    await phone.sync();
    expect(phone.get('tasks', 't1')!['deleted'], isTrue);
    expect(phone.ledger.hasPending, isFalse);
    expect(tablet.ledger.hasPending, isFalse);
  });

  test('a stale push is answered with the server copy', () async {
    final cloud = InMemorySyncBackend();
    await cloud.push('events', [
      {'id': 'e', 'title': 'server', 'updatedAt': at(9)},
    ]);
    final d = Device(cloud);
    // Simulate a device whose pull already happened, then edits an old copy.
    await d.ledger.setCursor('events', '999');
    await d.edit('events', {'id': 'e', 'title': 'stale', 'updatedAt': at(1)});
    await d.sync();
    expect(d.get('events', 'e')!['title'], 'server');
    expect(d.ledger.dirtyIds('events'), isEmpty);
  });

  test('revoked calendar removes the calendar and its events locally', () async {
    final cloud = _RevokingBackend();
    final d = Device(cloud);
    await d.store.put('calendars', 'c1', {'id': 'c1', 'name': 'Team', 'updatedAt': at(1)});
    await d.store.put('events', 'e1', {'id': 'e1', 'calendarId': 'c1', 'updatedAt': at(1)});
    await d.store.put('events', 'e2', {'id': 'e2', 'updatedAt': at(1)});
    final report = await d.sync();
    expect(d.get('calendars', 'c1'), isNull);
    expect(d.get('events', 'e1'), isNull);
    expect(d.get('events', 'e2'), isNotNull);
    expect(report.changedCollections, containsAll(['calendars', 'events']));
  });

  test('markEverythingDirty uploads a whole local workspace', () async {
    final cloud = InMemorySyncBackend();
    final d = Device(cloud);
    for (var i = 0; i < 900; i++) {
      await d.store.put('tasks', 't$i', {'id': 't$i', 'updatedAt': at(1)});
    }
    await d.ledger.markEverythingDirty();
    await d.sync();
    expect((await cloud.pull('tasks', null)).records, hasLength(900));
    expect(d.ledger.hasPending, isFalse);
  });
}

class _RevokingBackend extends InMemorySyncBackend {
  @override
  Future<PullPage> pull(String collection, String? cursor) async => collection == 'calendars' && cursor == null
      ? PullPage([
          {'id': 'c1', 'deleted': true, 'revoked': true, 'updatedAt': at(5)},
        ], '1')
      : super.pull(collection, cursor);
}
