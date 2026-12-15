import '../data/models/calendar_event.dart';

/// Exports events to iCalendar (RFC 5545) so they can be imported into any
/// calendar app, attached to emails, or shared.
class IcsExporter {
  const IcsExporter();

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _utc(DateTime d) {
    final u = d.toUtc();
    return '${u.year}${_two(u.month)}${_two(u.day)}T${_two(u.hour)}${_two(u.minute)}${_two(u.second)}Z';
  }

  static String _date(DateTime d) => '${d.year}${_two(d.month)}${_two(d.day)}';

  static String _escape(String s) =>
      s.replaceAll('\\', '\\\\').replaceAll(';', '\\;').replaceAll(',', '\\,').replaceAll('\n', '\\n');

  /// Lines longer than 75 octets must be folded (we fold on characters,
  /// which is safe for UTF-8 readers in practice).
  static String _fold(String line) {
    if (line.length <= 74) return line;
    final b = StringBuffer();
    for (var i = 0; i < line.length; i += 73) {
      if (i > 0) b.write('\r\n ');
      b.write(line.substring(i, i + 73 > line.length ? line.length : i + 73));
    }
    return b.toString();
  }

  String export(Iterable<CalendarEvent> events, {DateTime? now}) {
    final stamp = _utc(now ?? DateTime.now());
    final lines = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Kalindar//Smart Calendar//UG-EN-TR',
      'CALSCALE:GREGORIAN',
    ];
    for (final e in events.where((e) => !e.deleted)) {
      lines.add('BEGIN:VEVENT');
      lines.add('UID:${e.seriesId ?? e.id}@kalindar.app');
      lines.add('DTSTAMP:$stamp');
      if (e.allDay) {
        lines.add('DTSTART;VALUE=DATE:${_date(e.start)}');
        lines.add('DTEND;VALUE=DATE:${_date(e.end)}');
      } else {
        lines.add('DTSTART:${_utc(e.start)}');
        lines.add('DTEND:${_utc(e.end)}');
      }
      lines.add('SUMMARY:${_escape(e.title)}');
      if (e.notes.isNotEmpty) lines.add('DESCRIPTION:${_escape(e.notes)}');
      if (e.location != null) lines.add('LOCATION:${_escape(e.location!.name)}');
      lines.add('CATEGORIES:${e.category.name.toUpperCase()}');
      if (e.recurrence != null) lines.add('RRULE:${e.recurrence!.toRRule()}');
      for (final ex in e.exceptions) {
        lines.add('EXDATE:${_utc(ex)}');
      }
      if (e.seriesId != null && e.originalStart != null) {
        lines.add('RECURRENCE-ID:${_utc(e.originalStart!)}');
      }
      for (final m in e.reminderMinutes) {
        lines.addAll(['BEGIN:VALARM', 'ACTION:DISPLAY', 'DESCRIPTION:${_escape(e.title)}', 'TRIGGER:-PT${m}M', 'END:VALARM']);
      }
      lines.add('END:VEVENT');
    }
    lines.add('END:VCALENDAR');
    return '${lines.map(_fold).join('\r\n')}\r\n';
  }
}
