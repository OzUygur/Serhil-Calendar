import 'dart:convert';

import 'package:kalindar_server/kalindar_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

/// In-process client: calls the shelf handler directly (no sockets).
class Client {
  Client(this.handler);
  final Handler handler;
  String? token;

  Future<(int, Map<String, dynamic>)> call(String method, String path, [Object? body]) async {
    final res = await handler(Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body == null ? null : jsonEncode(body),
      headers: {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      },
    ));
    final text = await res.readAsString();
    return (res.statusCode, text.isEmpty ? <String, dynamic>{} : jsonDecode(text) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> register(String email, {String password = 'correct horse'}) async {
    final (status, body) = await call('POST', '/api/auth/register', {'email': email, 'password': password, 'name': email.split('@').first});
    expect(status, 201, reason: '$body');
    token = body['token'] as String;
    return body;
  }

  Future<List<Map<String, dynamic>>> pull(String collection, {int since = 0}) async {
    final (status, body) = await call('GET', '/api/sync/$collection?since=$since');
    expect(status, 200, reason: '$body');
    return (body['records'] as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> push(String collection, List<Map<String, dynamic>> records) async {
    final (status, body) = await call('POST', '/api/sync/$collection', {'records': records});
    expect(status, 200, reason: '$body');
    return body;
  }
}

String ts(int minute) => DateTime.utc(2027, 1, 5, 10, minute).toIso8601String();

void main() {
  late SyncStore store;
  late Handler handler;

  setUp(() {
    store = SyncStore.open(':memory:');
    handler = Api(store, const ServerConfig(jwtSecret: 'test-secret-test-secret-test-secret!!', passwordIterations: 1000)).handler;
  });
  tearDown(() => store.close());

  test('password hashing and JWT', () {
    final h = Passwords.hash('pa55word', iterations: 1000);
    expect(Passwords.verify('pa55word', h), isTrue);
    expect(Passwords.verify('wrong', h), isFalse);
    final jwt = Jwt('k' * 40);
    final t = jwt.sign({'sub': 'u1'});
    expect(jwt.verify(t)?['sub'], 'u1');
    expect(Jwt('x' * 40).verify(t), isNull, reason: 'other secret');
    expect(jwt.verify('${t}x'), isNull, reason: 'tampered');
    expect(jwt.verify(jwt.sign({'sub': 'u'}, ttl: const Duration(seconds: -1))), isNull, reason: 'expired');
  });

  test('register, login, bad credentials, duplicate e-mail, auth required', () async {
    final a = Client(handler);
    final session = await a.register('Ada@Example.com');
    expect(session['user']['email'], 'ada@example.com');
    expect(session['hasData'], isFalse);

    final b = Client(handler);
    expect((await b.call('POST', '/api/auth/login', {'email': 'ada@example.com', 'password': 'nope'})).$1, 401);
    final (ok, body) = await b.call('POST', '/api/auth/login', {'email': 'ADA@example.com', 'password': 'correct horse'});
    expect(ok, 200);
    expect(body['token'], isNotEmpty);
    expect((await b.call('POST', '/api/auth/register', {'email': 'ada@example.com', 'password': '12345678'})).$1, 409);
    expect((await b.call('POST', '/api/auth/register', {'email': 'x@y.z', 'password': 'short'})).$1, 400);

    expect((await Client(handler).call('GET', '/api/sync/tasks')).$1, 401);
    expect((await a.call('GET', '/api/sync/nope')).$1, 404);
  });

  test('personal records: incremental pull, last-write-wins, per-user isolation', () async {
    final a = Client(handler);
    await a.register('a@x.io');
    final r = await a.push('journal', [
      {'id': '2027-01-05', 'notes': 'first', 'updatedAt': ts(1)},
    ]);
    expect(r['accepted'], 1);

    // Older write loses and the server copy comes back as a conflict.
    final stale = await a.push('journal', [
      {'id': '2027-01-05', 'notes': 'stale', 'updatedAt': ts(0)},
    ]);
    expect(stale['accepted'], 0);
    expect((stale['conflicts'] as List).single['notes'], 'first');

    final (_, page) = await a.call('GET', '/api/sync/journal?since=0');
    expect((page['records'] as List).single['notes'], 'first');
    final cursor = page['cursor'] as int;
    expect(await a.pull('journal', since: cursor), isEmpty, reason: 'nothing new after cursor');

    await a.push('journal', [
      {'id': '2027-01-05', 'notes': 'second', 'updatedAt': ts(2)},
    ]);
    expect((await a.pull('journal', since: cursor)).single['notes'], 'second');

    // Another user has their own page with the same day id.
    final b = Client(handler);
    await b.register('b@x.io');
    expect(await b.pull('journal'), isEmpty);
    await b.push('journal', [
      {'id': '2027-01-05', 'notes': 'b', 'updatedAt': ts(0)},
    ]);
    expect((await a.pull('journal')).single['notes'], 'second');
    expect((await b.pull('journal')).single['notes'], 'b');

    final (_, me) = await a.call('GET', '/api/me');
    expect(me['hasData'], isTrue);
  });

  test('shared calendars: roles, visibility, new member backfill, revocation', () async {
    final owner = Client(handler);
    await owner.register('owner@x.io');
    final editor = Client(handler);
    await editor.register('editor@x.io');
    final viewer = Client(handler);
    await viewer.register('viewer@x.io');
    final stranger = Client(handler);
    await stranger.register('stranger@x.io');

    Map<String, dynamic> calendar(List<Map<String, String>> members, int minute) => {
          'id': 'cal-1',
          'name': 'Family',
          'kind': 'family',
          'myRole': 'owner',
          'members': members,
          'updatedAt': ts(minute),
        };

    await owner.push('events', [
      {'id': 'ev-1', 'title': 'Dinner', 'calendarId': 'cal-1', 'updatedAt': ts(1)},
      {'id': 'ev-private', 'title': 'Doctor', 'updatedAt': ts(1)},
    ]);
    await owner.push('calendars', [
      calendar([
        {'name': 'Ed', 'role': 'editor', 'contact': 'Editor@x.io'},
        {'name': 'Vi', 'role': 'viewer', 'contact': 'viewer@x.io'},
      ], 2),
    ]);

    // Members see the calendar with their own role, and its events (backfilled).
    final edCals = await editor.pull('calendars');
    expect(edCals.single['myRole'], 'editor');
    expect((await viewer.pull('calendars')).single['myRole'], 'viewer');
    expect((await editor.pull('events')).map((e) => e['id']), ['ev-1']);
    expect(await stranger.pull('events'), isEmpty);
    expect(await stranger.pull('calendars'), isEmpty);

    // Editor may change the shared event; viewer and stranger may not.
    expect((await editor.push('events', [
      {'id': 'ev-1', 'title': 'Dinner at 7', 'calendarId': 'cal-1', 'updatedAt': ts(3)},
    ]))['accepted'], 1);
    final viewerTry = await viewer.push('events', [
      {'id': 'ev-1', 'title': 'hacked', 'calendarId': 'cal-1', 'updatedAt': ts(4)},
    ]);
    expect(viewerTry['accepted'], 0);
    expect((viewerTry['rejected'] as List).single['title'], 'Dinner at 7');
    final strangerTry = await stranger.push('events', [
      {'id': 'ev-1', 'title': 'hacked', 'calendarId': 'cal-1', 'updatedAt': ts(5)},
    ]);
    expect((strangerTry['rejected'] as List).single['deleted'], isTrue, reason: 'stranger learns nothing');
    expect((await stranger.push('events', [
      {'id': 'ev-new', 'title': 'spam', 'calendarId': 'cal-1', 'updatedAt': ts(5)},
    ]))['accepted'], 0, reason: 'cannot add to a calendar they are not in');

    // Only the owner can change members; the editor's attempt is rejected.
    expect((await editor.push('calendars', [calendar([], 6)]))['accepted'], 0);
    expect((await owner.pull('events')).firstWhere((e) => e['id'] == 'ev-1')['title'], 'Dinner at 7');

    // Owner removes the viewer: the viewer gets a revocation tombstone.
    final viewerCursorCals = await viewer.call('GET', '/api/sync/calendars?since=0');
    await owner.push('calendars', [
      calendar([
        {'name': 'Ed', 'role': 'editor', 'contact': 'editor@x.io'},
      ], 7),
    ]);
    final after = await viewer.pull('calendars', since: viewerCursorCals.$2['cursor'] as int);
    expect(after.single['deleted'], isTrue);
    expect(after.single['revoked'], isTrue);
    expect(await viewer.pull('events'), isEmpty);

    // The private event was never visible to members.
    expect((await editor.pull('events')).map((e) => e['id']), isNot(contains('ev-private')));
  });

  test('deleting an account erases private data and tombstones shared records', () async {
    final a = Client(handler);
    await a.register('gone@x.io');
    await a.push('tasks', [
      {'id': 't1', 'title': 'secret', 'updatedAt': ts(1)},
    ]);
    await a.push('calendars', [
      {'id': 'c1', 'name': 'Team', 'members': [{'name': 'B', 'role': 'viewer', 'contact': 'b@x.io'}], 'updatedAt': ts(1)},
    ]);
    final b = Client(handler);
    await b.register('b@x.io');
    expect(await b.pull('calendars'), hasLength(1));

    expect((await a.call('DELETE', '/api/me', {'password': 'wrong'})).$1, 401);
    expect((await a.call('DELETE', '/api/me', {'password': 'correct horse'})).$1, 200);
    expect((await a.call('GET', '/api/me')).$1, 401);
    final cal = (await b.pull('calendars')).single;
    expect(cal['deleted'], isTrue);
    expect(cal.containsKey('name'), isFalse, reason: 'content erased');
    expect(store.db.select("SELECT * FROM records WHERE collection = 'tasks'"), isEmpty);
  });

  test('changing the password invalidates old tokens', () async {
    final a = Client(handler);
    await a.register('pw@x.io');
    final old = a.token;
    final (status, body) = await a.call('POST', '/api/me/password', {'current': 'correct horse', 'password': 'new password!'});
    expect(status, 200);
    a.token = old;
    expect((await a.call('GET', '/api/me')).$1, 401);
    a.token = body['token'] as String;
    expect((await a.call('GET', '/api/me')).$1, 200);
  });
}
