import 'syncable.dart';

enum SharedCalendarKind { family, classroom, department }

/// Role-based permissions on a shared calendar.
enum CalendarRole { owner, editor, viewer }

class CalendarMember {
  const CalendarMember({required this.name, required this.role, this.contact});
  final String name;
  final CalendarRole role;
  final String? contact;

  Map<String, dynamic> toJson() => {'name': name, 'role': role.name, 'contact': contact};
  factory CalendarMember.fromJson(Map<String, dynamic> j) => CalendarMember(
        name: j['name'] as String? ?? '',
        role: CalendarRole.values.asNameMap()[j['role']] ?? CalendarRole.viewer,
        contact: j['contact'] as String?,
      );
}

class SharedCalendar implements Syncable {
  SharedCalendar({
    required this.id,
    required this.name,
    required this.kind,
    this.myRole = CalendarRole.owner,
    this.members = const [],
    this.colorIndex = 0,
    DateTime? updatedAt,
    this.deleted = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  @override
  final String id;
  final String name;
  final SharedCalendarKind kind;

  /// The current user's role on this calendar.
  final CalendarRole myRole;
  final List<CalendarMember> members;
  final int colorIndex;
  @override
  final DateTime updatedAt;
  @override
  final bool deleted;

  bool get canEdit => myRole != CalendarRole.viewer;
  bool get canManageMembers => myRole == CalendarRole.owner;

  SharedCalendar copyWith({String? name, CalendarRole? myRole, List<CalendarMember>? members, bool? deleted}) =>
      SharedCalendar(
        id: id,
        name: name ?? this.name,
        kind: kind,
        myRole: myRole ?? this.myRole,
        members: members ?? this.members,
        colorIndex: colorIndex,
        updatedAt: DateTime.now(),
        deleted: deleted ?? this.deleted,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'myRole': myRole.name,
        'members': members.map((m) => m.toJson()).toList(),
        'colorIndex': colorIndex,
        'updatedAt': updatedAt.toIso8601String(),
        'deleted': deleted,
      };

  factory SharedCalendar.fromJson(Map<String, dynamic> j) => SharedCalendar(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        kind: SharedCalendarKind.values.asNameMap()[j['kind']] ?? SharedCalendarKind.family,
        myRole: CalendarRole.values.asNameMap()[j['myRole']] ?? CalendarRole.owner,
        members: (j['members'] as List? ?? const [])
            .map((m) => CalendarMember.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList(),
        colorIndex: (j['colorIndex'] as num?)?.toInt() ?? 0,
        updatedAt: parseDate(j['updatedAt']),
        deleted: j['deleted'] as bool? ?? false,
      );
}
