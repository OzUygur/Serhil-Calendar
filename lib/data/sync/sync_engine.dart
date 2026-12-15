import 'dart:async';

import '../store/json_store.dart';

typedef SyncRecord = Map<String, dynamic>;

/// One page of changes from the server, after [cursor] was handed out.
class PullPage {
  const PullPage(this.records, this.cursor, {this.more = false});
  final List<SyncRecord> records;

  /// Opaque position to resume from next time.
  final String? cursor;
  final bool more;
}

class PushOutcome {
  const PushOutcome({this.serverWins = const []});

  /// Records the server kept instead of ours (newer copy, or no permission):
  /// the device must take these.
  final List<SyncRecord> serverWins;
}

/// The session is no longer valid (expired token, password changed, account deleted).
class SyncAuthException implements Exception {
  const SyncAuthException();
}

/// Offline, server down, timeouts…: try again later, nothing is lost.
class SyncNetworkException implements Exception {
  const SyncNetworkException(this.cause);
  final Object cause;
  @override
  String toString() => 'SyncNetworkException($cause)';
}

/// Cloud side of sync. [HttpSyncBackend] talks to the Kalindar server;
/// [InMemorySyncBackend] is used in tests.
abstract class SyncBackend {
  Future<PullPage> pull(String collection, String? cursor);
  Future<PushOutcome> push(String collection, List<SyncRecord> records);

  /// Optional realtime channel: emits collection names that changed remotely.
  Stream<String> get changes => const Stream.empty();
}

DateTime updatedAtOf(SyncRecord r) => DateTime.tryParse(r['updatedAt'] as String? ?? '') ?? DateTime(1970);

/// Last-write-wins: the remote copy replaces ours only if strictly newer.
bool remoteWins(SyncRecord? local, SyncRecord remote) =>
    local == null || updatedAtOf(remote).isAfter(updatedAtOf(local));

/// Result of merging a batch of records into local data (used by backup import).
class MergeResult {
  const MergeResult({required this.merged, required this.changedLocally, required this.toPush});
  final Map<String, SyncRecord> merged;
  final Set<String> changedLocally;
  final List<SyncRecord> toPush;
}

/// Last-write-wins merge of [local] and [remote] records keyed by `id`.
/// Ties keep the local copy (so a device never flip-flops on its own edit).
MergeResult mergeRecords(List<SyncRecord> local, List<SyncRecord> remote) {
  final merged = <String, SyncRecord>{for (final r in local) r['id'] as String: r};
  final remoteById = <String, SyncRecord>{};
  final changed = <String>{};
  for (final r in remote) {
    final id = r['id'] as String;
    remoteById[id] = r;
    if (remoteWins(merged[id], r)) {
      merged[id] = r;
      changed.add(id);
    }
  }
  final toPush = <SyncRecord>[
    for (final r in local)
      if (!remoteById.containsKey(r['id']) || updatedAtOf(r).isAfter(updatedAtOf(remoteById[r['id']]!))) r,
  ];
  return MergeResult(merged: merged, changedLocally: changed, toPush: toPush);
}

/// Per-device sync bookkeeping, persisted next to the data: which records
/// changed locally since the last successful push ("outbox") and how far
/// each collection has been pulled.
class SyncLedger {
  SyncLedger(this.store);
  final JsonStore store;
  static const _doc = 'sync';

  Map<String, dynamic> get _data => store.readDoc(_doc) ?? {'cursors': <String, dynamic>{}, 'dirty': <String, dynamic>{}};

  String? cursor(String collection) => (_data['cursors'] as Map?)?[collection] as String?;

  Set<String> dirtyIds(String collection) =>
      {for (final id in ((_data['dirty'] as Map?)?[collection] as List? ?? const [])) '$id'};

  bool get hasPending => ((_data['dirty'] as Map?) ?? const {}).values.any((v) => (v as List).isNotEmpty);

  Future<void> _edit(void Function(Map<String, dynamic> cursors, Map<String, dynamic> dirty) f) {
    final d = _data;
    final cursors = Map<String, dynamic>.from(d['cursors'] as Map? ?? const {});
    final dirty = Map<String, dynamic>.from(d['dirty'] as Map? ?? const {});
    f(cursors, dirty);
    return store.writeDoc(_doc, {'cursors': cursors, 'dirty': dirty});
  }

  Future<void> markDirty(String collection, Iterable<String> ids) => _edit((_, dirty) {
        dirty[collection] = {...dirtyIds(collection), ...ids}.toList();
      });

  Future<void> clearDirty(String collection, Iterable<String> ids) => _edit((_, dirty) {
        final remove = ids.toSet();
        dirty[collection] = dirtyIds(collection).where((id) => !remove.contains(id)).toList();
      });

  Future<void> setCursor(String collection, String? cursor) => _edit((cursors, _) => cursors[collection] = cursor);

  /// Everything on this device should be uploaded (new account / merge).
  Future<void> markEverythingDirty() => _edit((cursors, dirty) {
        for (final c in HiveJsonStore.collections) {
          dirty[c] = [for (final r in store.readAll(c)) r['id']];
        }
      });

  /// Forget sync state (signed out / switching account).
  Future<void> reset() => store.writeDoc(_doc, {'cursors': <String, dynamic>{}, 'dirty': <String, dynamic>{}});
}

class SyncReport {
  const SyncReport(this.changedCollections, this.remoteChanges);
  final Set<String> changedCollections;
  final int remoteChanges;
}

/// One sync pass: for each collection pull remote changes (last-write-wins),
/// then push the outbox. Calendars go first so the server knows a calendar
/// before events are added to it.
class SyncRunner {
  SyncRunner(this.store, this.backend, this.ledger);
  final JsonStore store;
  final SyncBackend backend;
  final SyncLedger ledger;

  static const order = ['calendars', 'events', 'tasks', 'goals', 'habits', 'journal'];
  static const batch = 400;

  Future<SyncReport> run() async {
    final changed = <String>{};
    var remoteChanges = 0;
    for (final c in order) {
      final local = {for (final r in store.readAll(c)) r['id'] as String: r};

      // ---- pull
      var cursor = ledger.cursor(c);
      while (true) {
        final page = await backend.pull(c, cursor);
        for (final r in page.records) {
          final id = r['id'] as String?;
          if (id == null) continue;
          if (c == 'calendars' && r['revoked'] == true) {
            // Removed from a shared calendar: drop it and its events here.
            await store.remove(c, id);
            local.remove(id);
            final gone = [for (final e in store.readAll('events')) if (e['calendarId'] == id) e['id'] as String];
            for (final e in gone) {
              await store.remove('events', e);
            }
            await ledger.clearDirty('events', gone);
            changed.addAll(['calendars', 'events']);
            remoteChanges++;
            continue;
          }
          if (remoteWins(local[id], r)) {
            await store.put(c, id, r);
            local[id] = r;
            await ledger.clearDirty(c, [id]); // our older edit lost
            changed.add(c);
            remoteChanges++;
          }
        }
        cursor = page.cursor;
        await ledger.setCursor(c, cursor);
        if (!page.more) break;
      }

      // ---- push
      final dirty = ledger.dirtyIds(c).toList();
      for (var i = 0; i < dirty.length; i += batch) {
        final ids = dirty.sublist(i, i + batch > dirty.length ? dirty.length : i + batch);
        final records = [for (final id in ids) if (local[id] != null) local[id]!];
        final outcome = records.isEmpty ? const PushOutcome() : await backend.push(c, records);
        for (final w in outcome.serverWins) {
          final id = w['id'] as String;
          await store.put(c, id, w);
          changed.add(c);
          remoteChanges++;
        }
        // Clear only what was pushed unchanged (an edit made meanwhile stays queued).
        final current = {for (final r in store.readAll(c)) r['id'] as String: r};
        await ledger.clearDirty(c, [
          for (final id in ids)
            if (current[id] == null || local[id] == null || updatedAtOf(current[id]!) == updatedAtOf(local[id]!) || outcome.serverWins.any((w) => w['id'] == id)) id,
        ]);
      }
    }
    return SyncReport(changed, remoteChanges);
  }
}

/// A backend that keeps everything in memory. Used in tests; two devices
/// sharing one [InMemorySyncBackend] behave like two phones on one account.
class InMemorySyncBackend extends SyncBackend {
  final Map<String, Map<String, (int, SyncRecord)>> _server = {};
  final _controller = StreamController<String>.broadcast();
  int _seq = 0;

  @override
  Future<PullPage> pull(String collection, String? cursor) async {
    final since = int.tryParse(cursor ?? '') ?? 0;
    final rows = (_server[collection] ?? const {}).values.where((e) => e.$1 > since).toList()..sort((a, b) => a.$1.compareTo(b.$1));
    return PullPage(
      [for (final r in rows) Map<String, dynamic>.from(r.$2)],
      rows.isEmpty ? cursor : '${rows.last.$1}',
    );
  }

  @override
  Future<PushOutcome> push(String collection, List<SyncRecord> records) async {
    final table = _server[collection] ??= {};
    final wins = <SyncRecord>[];
    for (final r in records) {
      final existing = table[r['id']];
      if (existing != null && updatedAtOf(existing.$2).isAfter(updatedAtOf(r))) {
        wins.add(Map<String, dynamic>.from(existing.$2));
        continue;
      }
      table[r['id'] as String] = (++_seq, Map<String, dynamic>.from(r));
    }
    if (records.isNotEmpty) _controller.add(collection);
    return PushOutcome(serverWins: wins);
  }

  @override
  Stream<String> get changes => _controller.stream;
}
