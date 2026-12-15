import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/providers.dart';
import 'event_editor.dart';
import 'event_insight.dart';

/// "Only this event" (true) / "All events" (false) / cancelled (null).
Future<bool?> askRecurringScope(BuildContext context) {
  final l = context.l10n;
  return showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(l.editRecurringTitle, style: Theme.of(c).textTheme.titleMedium),
        ),
        ListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(l.thisEventOnly),
          onTap: () => Navigator.pop(c, true),
        ),
        ListTile(
          leading: const Icon(Icons.event_repeat_outlined),
          title: Text(l.allEvents),
          onTap: () => Navigator.pop(c, false),
        ),
        const SizedBox(height: 12),
      ]),
    ),
  );
}

/// Restores the events collection to [snapshot] (for Undo).
void restoreEvents(WidgetRef ref, List<CalendarEvent> snapshot) {
  final notifier = ref.read(eventsProvider.notifier);
  final before = {for (final e in snapshot) e.id: e};
  final now = ref.read(eventsProvider);
  final changes = <CalendarEvent>[
    for (final e in now)
      if (!before.containsKey(e.id)) e.copyWith(deleted: true),
    for (final e in snapshot)
      if (!identical(now.where((n) => n.id == e.id).firstOrNull, e)) e.copyWith(),
  ];
  notifier.upsertAll(changes);
}

/// Drag-and-drop / swipe reschedule with recurring-scope prompt, haptics,
/// conflict warning and Undo.
Future<void> moveOccurrence(BuildContext context, WidgetRef ref, EventOccurrence occ, DateTime newStart) async {
  final l = context.l10n;
  final dt = DateText.of(context);
  final calendar = ref.read(calendarsProvider).where((c) => c.id == occ.event.calendarId).firstOrNull;
  if (calendar != null && !calendar.canEdit) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.readOnlyCalendar)));
    return;
  }
  var thisOnly = true;
  if (occ.event.isRecurring) {
    final scope = await askRecurringScope(context);
    if (scope == null) return;
    thisOnly = scope;
  }
  final snapshot = [...ref.read(eventsProvider)];
  ref.read(eventsProvider.notifier).moveOccurrence(occ, newStart, thisOnly: thisOnly);
  Haptics.success();

  final newEnd = newStart.add(occ.end.difference(occ.start));
  final sameDay = ref.read(dayOccurrencesProvider(newStart));
  final conflicts = ref
      .read(conflictDetectorProvider)
      .conflictsWith(newStart, newEnd, sameDay, ignoreEventId: occ.event.id)
      .where((o) => o.event.seriesId != occ.event.id)
      .toList();
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(conflicts.isEmpty
        ? l.movedTo('${dt.dayMonth(newStart)} ${dt.time(newStart)}')
        : '${l.conflictTitle}: ${conflicts.map((c) => c.event.title).join(', ')}'),
    action: SnackBarAction(label: l.undo, onPressed: () => restoreEvents(ref, snapshot)),
  ));
}

Future<void> deleteOccurrence(BuildContext context, WidgetRef ref, EventOccurrence occ) async {
  var thisOnly = false;
  if (occ.event.isRecurring) {
    final scope = await askRecurringScope(context);
    if (scope == null) return;
    thisOnly = scope;
  }
  final snapshot = [...ref.read(eventsProvider)];
  ref.read(eventsProvider.notifier).deleteOccurrence(occ, thisOnly: thisOnly);
  Haptics.heavy();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text('${context.l10n.delete}: ${occ.event.title}'),
    action: SnackBarAction(label: context.l10n.undo, onPressed: () => restoreEvents(ref, snapshot)),
  ));
}

Future<void> openEventEditor(BuildContext context, {EventOccurrence? occurrence, CalendarEvent? template}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EventEditorSheet(occurrence: occurrence, template: template),
    );

/// Read-only detail sheet with weather/commute and actions.
Future<void> showEventDetails(BuildContext context, EventOccurrence occ) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => _EventDetails(occ: occ),
    );

class _EventDetails extends ConsumerWidget {
  const _EventDetails({required this.occ});
  final EventOccurrence occ;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final e = occ.event;
    final color = context.categoryColor(e.category);
    final calendar = ref.watch(calendarsProvider).where((c) => c.id == e.calendarId).firstOrNull;
    final canEdit = calendar?.canEdit ?? true;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(width: 6, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 12),
              Expanded(child: Text(e.title, style: Theme.of(context).textTheme.titleLarge)),
            ]),
            const SizedBox(height: 12),
            _row(context, Icons.schedule, e.allDay ? '${dt.weekdayDayMonth(occ.start)} · ${l.allDay}' : '${dt.weekdayDayMonth(occ.start)} · ${dt.timeRange(occ.start, occ.end)}'),
            _row(context, categoryIcon(e.category), '${l.categoryLabel(e.category)} · ${l.kindLabel(e.kind)}'),
            if (e.isRecurring) _row(context, Icons.repeat, l.recurrenceLabel(e.recurrence)),
            if (e.location != null) _row(context, Icons.place_outlined, e.location!.name),
            if (calendar != null) _row(context, Icons.group_outlined, '${calendar.name} · ${l.calendarRoleLabel(calendar.myRole)}'),
            if (e.reminderMinutes.isNotEmpty)
              _row(context, e.persistentAlarm ? Icons.alarm : Icons.notifications_none,
                  e.reminderMinutes.map(l.reminderLabel).join(', ')),
            if (e.notes.isNotEmpty) _row(context, Icons.notes, e.notes),
            EventInsightChips(occurrence: occ),
            const SizedBox(height: 16),
            if (canEdit)
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.delete),
                    onPressed: () {
                      Navigator.pop(context);
                      deleteOccurrence(context, ref, occ);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l.edit),
                    onPressed: () {
                      Navigator.pop(context);
                      openEventEditor(context, occurrence: occ);
                    },
                  ),
                ),
              ])
            else
              Text(l.readOnlyCalendar, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      );
}
