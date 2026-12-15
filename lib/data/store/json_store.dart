import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

/// Offline-first key/value storage of JSON documents, grouped in collections.
///
/// Reads are synchronous (boxes are opened once at start-up) so Riverpod
/// notifiers can build their initial state without a loading spinner.
abstract class JsonStore {
  List<Map<String, dynamic>> readAll(String collection);
  Future<void> put(String collection, String id, Map<String, dynamic> json);
  Future<void> remove(String collection, String id);
  Map<String, dynamic>? readDoc(String key);
  Future<void> writeDoc(String key, Map<String, dynamic> json);
}

/// Hive-backed implementation (IndexedDB on web, files on iOS/Android).
/// Documents are stored as JSON strings so no generated type adapters are
/// needed and the on-disk format equals the sync wire format.
class HiveJsonStore implements JsonStore {
  HiveJsonStore._(this._boxes, this._docs);

  static const collections = ['events', 'tasks', 'goals', 'habits', 'calendars', 'journal'];

  final Map<String, Box<String>> _boxes;
  final Box<String> _docs;

  static Future<HiveJsonStore> open() async {
    await Hive.initFlutter('kalindar');
    final boxes = <String, Box<String>>{};
    for (final c in collections) {
      boxes[c] = await Hive.openBox<String>(c);
    }
    final docs = await Hive.openBox<String>('docs');
    return HiveJsonStore._(boxes, docs);
  }

  Box<String> _box(String c) => _boxes[c] ?? (throw ArgumentError('Unknown collection $c'));

  @override
  List<Map<String, dynamic>> readAll(String collection) => _box(collection)
      .values
      .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
      .toList();

  @override
  Future<void> put(String collection, String id, Map<String, dynamic> json) =>
      _box(collection).put(id, jsonEncode(json));

  @override
  Future<void> remove(String collection, String id) => _box(collection).delete(id);

  @override
  Map<String, dynamic>? readDoc(String key) {
    final s = _docs.get(key);
    return s == null ? null : Map<String, dynamic>.from(jsonDecode(s) as Map);
  }

  @override
  Future<void> writeDoc(String key, Map<String, dynamic> json) => _docs.put(key, jsonEncode(json));
}

/// In-memory implementation for tests and previews.
class MemoryJsonStore implements JsonStore {
  final Map<String, Map<String, Map<String, dynamic>>> _data = {};
  final Map<String, Map<String, dynamic>> _docs = {};

  @override
  List<Map<String, dynamic>> readAll(String collection) =>
      (_data[collection] ?? const {}).values.map((e) => Map<String, dynamic>.from(e)).toList();

  @override
  Future<void> put(String collection, String id, Map<String, dynamic> json) async {
    (_data[collection] ??= {})[id] = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
  }

  @override
  Future<void> remove(String collection, String id) async => _data[collection]?.remove(id);

  @override
  Map<String, dynamic>? readDoc(String key) => _docs[key];

  @override
  Future<void> writeDoc(String key, Map<String, dynamic> json) async => _docs[key] = json;
}
