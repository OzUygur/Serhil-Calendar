import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

import 'security.dart';

class User {
  const User({required this.id, required this.email, required this.name, required this.passwordHash, required this.createdAt});
  final String id;
  final String email;
  final String name;
  final String passwordHash;
  final String createdAt;

  Map<String, Object?> toPublicJson() => {'id': id, 'email': email, 'name': name, 'createdAt': createdAt};
}

class PullResult {
  const PullResult(this.records, this.cursor, this.more);
  final List<Map<String, Object?>> records;
  final int cursor;
  final bool more;
}

class PushResult {
  PushResult();
  int accepted = 0;

  /// Server copies that won over the pushed ones (newer `updatedAt`).
  final List<Map<String, Object?>> conflicts = [];

  /// Records the user may not change; the client should take these instead.
  final List<Map<String, Object?>> rejected = [];
}

class _Row {
  _Row(Row r)
      : owner = r['owner'] as String,
        calendarId = r['calendar_id'] as String?,
        updatedAt = DateTime.parse(r['updated_at'] as String),
        data = jsonDecode(r['data'] as String) as Map<String, Object?>;
  final String owner;
  final String? calendarId;
  final DateTime updatedAt;
  final Map<String, Object?> data;
}

enum Role { owner, editor, viewer }

/// SQLite-backed record store.
///
/// * Personal collections (tasks, goals, habits, journal) are private to
///   their user: the same record id (e.g. journal day `2027-01-05`) can exist
///   once per user.
/// * Shared collections (events, calendars) have global ids. A calendar is
///   visible to its owner and to every member whose `contact` is their
///   account e-mail; an event is visible to its creator and to everyone who
///   can see its calendar. Editors and owners may change events; only owners
///   may change a calendar (and therefore its members).
/// * Every write gets a new sequence number; clients pull "everything after
///   my cursor" so sync stays incremental.
class SyncStore {
  SyncStore(this.db) {
    _migrate();
  }

  factory SyncStore.open(String path) => SyncStore(path == ':memory:' ? sqlite3.openInMemory() : sqlite3.open(path));

  final Database db;

  static const personal = {'tasks', 'goals', 'habits', 'journal'};
  static const shared = {'events', 'calendars'};
  static bool isKnown(String collection) => personal.contains(collection) || shared.contains(collection);
  static const maxRecordBytes = 256 * 1024;

  void _migrate() {
    db.execute('PRAGMA journal_mode = WAL;');
    db.execute('PRAGMA foreign_keys = ON;');
    db.execute('PRAGMA busy_timeout = 5000;');
    db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        name TEXT NOT NULL DEFAULT '',
        pass TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS records (
        scope TEXT NOT NULL,
        collection TEXT NOT NULL,
        id TEXT NOT NULL,
        owner TEXT NOT NULL,
        calendar_id TEXT,
        updated_at TEXT NOT NULL,
        deleted INTEGER NOT NULL DEFAULT 0,
        seq INTEGER NOT NULL,
        data TEXT NOT NULL,
        PRIMARY KEY (scope, collection, id)
      );
      CREATE INDEX IF NOT EXISTS records_seq ON records (collection, seq);
      CREATE INDEX IF NOT EXISTS records_owner ON records (owner);
      CREATE INDEX IF NOT EXISTS records_calendar ON records (calendar_id);
      CREATE TABLE IF NOT EXISTS members (
        calendar_id TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE,
        role TEXT NOT NULL,
        PRIMARY KEY (calendar_id, email)
      );
      CREATE TABLE IF NOT EXISTS revocations (
        calendar_id TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE,
        seq INTEGER NOT NULL
      );
      CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value INTEGER NOT NULL);
      INSERT OR IGNORE INTO meta (key, value) VALUES ('seq', 0);
    ''');
  }

  void close() => db.dispose();

  int _nextSeq() {
    db.execute("UPDATE meta SET value = value + 1 WHERE key = 'seq'");
    return db.select("SELECT value FROM meta WHERE key = 'seq'").first['value'] as int;
  }

  T _tx<T>(T Function() body) {
    db.execute('BEGIN IMMEDIATE');
    try {
      final r = body();
      db.execute('COMMIT');
      return r;
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  // ------------------------------------------------------------------ users --

  User _user(Row r) => User(
        id: r['id'] as String,
        email: r['email'] as String,
        name: r['name'] as String,
        passwordHash: r['pass'] as String,
        createdAt: r['created_at'] as String,
      );

  User? userByEmail(String email) {
    final rows = db.select('SELECT * FROM users WHERE email = ?', [email.trim()]);
    return rows.isEmpty ? null : _user(rows.first);
  }

  User? userById(String id) {
    final rows = db.select('SELECT * FROM users WHERE id = ?', [id]);
    return rows.isEmpty ? null : _user(rows.first);
  }

  User createUser({required String email, required String name, required String passwordHash}) {
    final id = base64Url.encode(randomBytes(12));
    final now = DateTime.now().toUtc().toIso8601String();
    db.execute('INSERT INTO users (id, email, name, pass, created_at) VALUES (?, ?, ?, ?, ?)',
        [id, email.trim().toLowerCase(), name.trim(), passwordHash, now]);
    return userById(id)!;
  }

  void setPassword(String userId, String passwordHash) =>
      db.execute('UPDATE users SET pass = ? WHERE id = ?', [passwordHash, userId]);

  bool hasData(User u) =>
      db.select('SELECT 1 FROM records WHERE owner = ? AND deleted = 0 LIMIT 1', [u.id]).isNotEmpty;

  /// Deletes the account. Shared records the user created become tombstones so
  /// other members' devices remove them too; everything else is erased.
  void deleteUser(User u) => _tx(() {
        final shared = db.select("SELECT collection, id FROM records WHERE scope = 'g' AND owner = ?", [u.id]);
        final now = DateTime.now().toUtc().toIso8601String();
        for (final r in shared) {
          final seq = _nextSeq();
          db.execute(
            "UPDATE records SET deleted = 1, updated_at = ?, seq = ?, data = ? WHERE scope = 'g' AND collection = ? AND id = ?",
            [now, seq, jsonEncode({'id': r['id'], 'deleted': true, 'updatedAt': now}), r['collection'], r['id']],
          );
        }
        db.execute('DELETE FROM records WHERE scope = ?', ['u:${u.id}']);
        db.execute('DELETE FROM members WHERE email = ?', [u.email]);
        db.execute('DELETE FROM users WHERE id = ?', [u.id]);
      });

  // ------------------------------------------------------------ visibility --

  String _scope(User u, String collection) => personal.contains(collection) ? 'u:${u.id}' : 'g';

  Role? roleOn(User u, String calendarId) {
    final cal = db.select("SELECT owner FROM records WHERE scope = 'g' AND collection = 'calendars' AND id = ?", [calendarId]);
    if (cal.isNotEmpty && cal.first['owner'] == u.id) return Role.owner;
    final m = db.select('SELECT role FROM members WHERE calendar_id = ? AND email = ?', [calendarId, u.email]);
    if (m.isEmpty) return null;
    return Role.values.asNameMap()[m.first['role']] ?? Role.viewer;
  }

  bool _calendarExists(String id) =>
      db.select("SELECT 1 FROM records WHERE scope = 'g' AND collection = 'calendars' AND id = ?", [id]).isNotEmpty;

  static const _visibleCalendars =
      "SELECT id FROM records WHERE scope = 'g' AND collection = 'calendars' AND (owner = ?1 OR id IN (SELECT calendar_id FROM members WHERE email = ?2))";

  Map<String, Object?> _present(User u, String collection, _Row row) {
    if (collection != 'calendars' || row.data['deleted'] == true) return row.data;
    final role = row.owner == u.id ? Role.owner : (roleOn(u, row.data['id'] as String) ?? Role.viewer);
    return {...row.data, 'myRole': role.name};
  }

  // -------------------------------------------------------------------- pull --

  PullResult pull(User u, String collection, int since, {int limit = 500}) {
    final ResultSet rows;
    if (personal.contains(collection)) {
      rows = db.select(
        'SELECT * FROM records WHERE scope = ? AND collection = ? AND seq > ? ORDER BY seq LIMIT ?',
        ['u:${u.id}', collection, since, limit],
      );
    } else if (collection == 'calendars') {
      rows = db.select(
        "SELECT * FROM records WHERE scope = 'g' AND collection = 'calendars' AND seq > ?3 "
        'AND (owner = ?1 OR id IN (SELECT calendar_id FROM members WHERE email = ?2)) ORDER BY seq LIMIT ?4',
        [u.id, u.email, since, limit],
      );
    } else {
      rows = db.select(
        "SELECT * FROM records WHERE scope = 'g' AND collection = 'events' AND seq > ?3 "
        'AND (owner = ?1 OR calendar_id IN ($_visibleCalendars)) ORDER BY seq LIMIT ?4',
        [u.id, u.email, since, limit],
      );
    }
    final out = [for (final r in rows) _present(u, collection, _Row(r))];
    var cursor = rows.isEmpty ? since : rows.last['seq'] as int;
    final more = rows.length == limit;
    if (collection == 'calendars' && !more) {
      // Calendars this user was removed from: send a tombstone so the device
      // drops the calendar (and, client-side, its events).
      final revoked = db.select(
        'SELECT calendar_id, MAX(seq) AS seq FROM revocations WHERE email = ? AND seq > ? '
        'AND calendar_id NOT IN (SELECT calendar_id FROM members WHERE email = ?) GROUP BY calendar_id',
        [u.email, since, u.email],
      );
      final now = DateTime.now().toUtc().toIso8601String();
      for (final r in revoked) {
        out.add({'id': r['calendar_id'], 'deleted': true, 'updatedAt': now, 'revoked': true});
        if ((r['seq'] as int) > cursor) cursor = r['seq'] as int;
      }
    }
    return PullResult(out, cursor, more);
  }

  // -------------------------------------------------------------------- push --

  PushResult push(User u, String collection, List<Map<String, Object?>> records) => _tx(() {
        final result = PushResult();
        final scope = _scope(u, collection);
        for (final r in records) {
          final id = r['id'];
          final updatedAt = DateTime.tryParse('${r['updatedAt']}');
          final encoded = jsonEncode(r);
          if (id is! String || id.isEmpty || id.length > 128 || updatedAt == null || encoded.length > maxRecordBytes) {
            continue; // malformed: ignore
          }
          final existingRows = db.select('SELECT * FROM records WHERE scope = ? AND collection = ? AND id = ?', [scope, collection, id]);
          final existing = existingRows.isEmpty ? null : _Row(existingRows.first);

          if (!_mayWrite(u, collection, existing, r)) {
            final visible = existing != null && _mayRead(u, collection, existing);
            result.rejected.add(visible
                ? _present(u, collection, existing)
                : {'id': id, 'deleted': true, 'updatedAt': DateTime.now().toUtc().toIso8601String()});
            continue;
          }
          if (existing != null && existing.updatedAt.isAfter(updatedAt)) {
            result.conflicts.add(_present(u, collection, existing));
            continue;
          }
          final seq = _nextSeq();
          final calendarId = collection == 'events' ? r['calendarId'] as String? : null;
          // Per-user field: never store one member's view for everybody.
          final stored = collection == 'calendars' ? ({...r}..remove('myRole')) : r;
          db.execute(
            'INSERT INTO records (scope, collection, id, owner, calendar_id, updated_at, deleted, seq, data) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) '
            'ON CONFLICT (scope, collection, id) DO UPDATE SET calendar_id = excluded.calendar_id, '
            'updated_at = excluded.updated_at, deleted = excluded.deleted, seq = excluded.seq, data = excluded.data',
            [scope, collection, id, existing?.owner ?? u.id, calendarId, updatedAt.toUtc().toIso8601String(), r['deleted'] == true ? 1 : 0, seq, jsonEncode(stored)],
          );
          if (collection == 'calendars') _syncMembers(id, r, seq);
          result.accepted++;
        }
        return result;
      });

  bool _mayRead(User u, String collection, _Row row) {
    if (personal.contains(collection) || row.owner == u.id) return true;
    final calendarId = collection == 'calendars' ? row.data['id'] as String : row.calendarId;
    return calendarId != null && roleOn(u, calendarId) != null;
  }

  bool _mayWrite(User u, String collection, _Row? existing, Map<String, Object?> incoming) {
    if (personal.contains(collection)) return true;
    bool canEditCalendar(String? calendarId) {
      if (calendarId == null || !_calendarExists(calendarId)) return true; // personal / not shared yet
      final role = roleOn(u, calendarId);
      return role == Role.owner || role == Role.editor;
    }

    if (collection == 'calendars') {
      if (existing == null) return true;
      return existing.owner == u.id || roleOn(u, existing.data['id'] as String) == Role.owner;
    }
    // events
    final target = incoming['calendarId'] as String?;
    if (existing == null) return canEditCalendar(target);
    final mayEditExisting = existing.owner == u.id || (existing.calendarId != null && canEditCalendar(existing.calendarId));
    return mayEditExisting && (target == existing.calendarId || canEditCalendar(target));
  }

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void _syncMembers(String calendarId, Map<String, Object?> calendar, int seq) {
    final next = <String, String>{};
    if (calendar['deleted'] != true) {
      for (final m in (calendar['members'] as List? ?? const [])) {
        if (m is! Map) continue;
        final contact = '${m['contact'] ?? ''}'.trim().toLowerCase();
        if (!_email.hasMatch(contact)) continue;
        final role = Role.values.asNameMap()[m['role']] ?? Role.viewer;
        next[contact] = role.name;
      }
    }
    final current = {
      for (final r in db.select('SELECT email, role FROM members WHERE calendar_id = ?', [calendarId]))
        (r['email'] as String).toLowerCase(): r['role'] as String,
    };
    if (_sameMap(current, next)) return;
    db.execute('DELETE FROM members WHERE calendar_id = ?', [calendarId]);
    for (final e in next.entries) {
      db.execute('INSERT INTO members (calendar_id, email, role) VALUES (?, ?, ?)', [calendarId, e.key, e.value]);
    }
    for (final removed in current.keys.where((e) => !next.containsKey(e))) {
      db.execute('INSERT INTO revocations (calendar_id, email, seq) VALUES (?, ?, ?)', [calendarId, removed, seq]);
    }
    // New members must receive the calendar's existing events: move them past
    // everybody's cursor.
    db.execute("UPDATE records SET seq = ? WHERE scope = 'g' AND collection = 'events' AND calendar_id = ?", [seq, calendarId]);
  }

  static bool _sameMap(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}
