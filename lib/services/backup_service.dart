import 'dart:convert';

import '../data/store/json_store.dart';
import '../data/sync/sync_engine.dart';

/// Whole-workspace backup as one JSON document (works offline, no account).
/// Import merges with last-write-wins, so restoring an old backup never
/// overwrites newer edits.
class BackupService {
  const BackupService(this.store);
  final JsonStore store;

  static const format = 'kalindar-backup';

  String export({DateTime? now}) => const JsonEncoder.withIndent(' ').convert({
        'format': format,
        'version': 1,
        'exportedAt': (now ?? DateTime.now()).toIso8601String(),
        'settings': store.readDoc('settings'),
        'collections': {for (final c in HiveJsonStore.collections) c: store.readAll(c)},
      });

  /// Returns the number of records that changed; throws [FormatException]
  /// if [json] is not a Kalindar backup.
  Future<int> import(String json) async {
    final Object? doc;
    try {
      doc = jsonDecode(json);
    } on FormatException {
      throw const FormatException('not json');
    }
    if (doc is! Map || doc['format'] != format || doc['collections'] is! Map) {
      throw const FormatException('not a kalindar backup');
    }
    var changed = 0;
    final cols = doc['collections'] as Map;
    for (final c in HiveJsonStore.collections) {
      final remote = [
        for (final r in (cols[c] as List? ?? const []))
          if (r is Map && r['id'] is String) Map<String, dynamic>.from(r),
      ];
      final result = mergeRecords(store.readAll(c), remote);
      for (final id in result.changedLocally) {
        await store.put(c, id, result.merged[id]!);
      }
      changed += result.changedLocally.length;
    }
    return changed;
  }
}
