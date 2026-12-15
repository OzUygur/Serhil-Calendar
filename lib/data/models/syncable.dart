/// Every record that is stored locally and can be synced to the cloud.
///
/// Sync uses last-write-wins on [updatedAt]; deletions are tombstones
/// ([deleted] == true) so they propagate to other devices.
abstract interface class Syncable {
  String get id;
  DateTime get updatedAt;
  bool get deleted;
  Map<String, dynamic> toJson();
}

DateTime? parseDate(Object? v) => v == null ? null : DateTime.parse(v as String);
String? dateToJson(DateTime? d) => d?.toIso8601String();
