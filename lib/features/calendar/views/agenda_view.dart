import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/common.dart';
import '../../../data/models/calendar_event.dart';
import '../../../data/repositories/providers.dart';
import '../../events/event_actions.dart';
import '../../events/event_insight.dart';
import 'month_view.dart';
import 'timeline_grid.dart';

/// Event row used in agenda, month and today lists. Swipe towards the end
/// edge to move to tomorrow, towards the start edge to delete (directions
/// mirror automatically in RTL). Long-press to drag onto a month day.
class EventListTile extends ConsumerWidget {
  const EventListTile({super.key, required this.occurrence, this.draggable = false});
  final EventOccurrence occurrence;
  final bool draggable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final e = occurrence.event;
    final color = context.categoryColor(e.category);
    final scheme = Theme.of(context).colorScheme;
    final calendar = ref.watch(calendarsProvider).where((c) => c.id == e.calendarId).firstOrNull;

    final tile = Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showEventDetails(context, occurrence),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 58,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.allDay ? l.allDay : dt.time(occurrence.start), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                if (!e.allDay) Text(dt.time(occurrence.end), style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
              ]),
            ),
            Container(width: 4, height: 40, margin: const EdgeInsetsDirectional.only(end: 10), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Pill(label: l.categoryLabel(e.category), color: color, icon: kindIcon(e.kind)),
                  if (e.isRecurring) Icon(Icons.repeat, size: 14, color: scheme.onSurfaceVariant),
                  if (e.persistentAlarm) Icon(Icons.alarm, size: 14, color: scheme.onSurfaceVariant),
                  if (calendar != null) Icon(Icons.group_outlined, size: 14, color: scheme.onSurfaceVariant),
                  if (e.location != null)
                    Text(e.location!.name, style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
                ]),
                EventInsightChips(occurrence: occurrence),
              ]),
            ),
          ]),
        ),
      ),
    );

    final dismissible = Dismissible(
      key: ValueKey('agenda-${occurrence.key}'),
      background: _swipeBg(context, Icons.next_plan_outlined, l.swipeTomorrow, scheme.secondary, AlignmentDirectional.centerStart),
      secondaryBackground: _swipeBg(context, Icons.delete_outline, l.delete, Brand.weekend, AlignmentDirectional.centerEnd),
      confirmDismiss: (dir) async {
        Haptics.drag();
        if (dir == DismissDirection.startToEnd) {
          await moveOccurrence(context, ref, occurrence, occurrence.start.add(const Duration(days: 1)));
        } else {
          await deleteOccurrence(context, ref, occurrence);
        }
        return false; // the provider rebuild removes/moves the row
      },
      child: tile,
    );

    if (!draggable) return Padding(padding: const EdgeInsets.only(bottom: 8), child: dismissible);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LongPressDraggable<TimelineDrag>(
        data: DragOccurrence(occurrence),
        onDragStarted: Haptics.drag,
        feedback: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(12)),
            child: Text(e.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: tile),
        child: dismissible,
      ),
    );
  }

  static Widget _swipeBg(BuildContext context, IconData icon, String label, Color color, AlignmentDirectional align) =>
      Container(
        alignment: align,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(18)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: color), const SizedBox(width: 6), Text(label)]),
      );
}

/// One day's events as a list (month view bottom half).
class AgendaDayList extends ConsumerWidget {
  const AgendaDayList({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occs = ref.watch(dayOccurrencesProvider(day));
    final holidays = ref.watch(holidaysByDayProvider(day.year))[DateTime(day.year, day.month, day.day)] ?? const [];
    final l = context.l10n;
    final dt = DateText.of(context);
    final hijri = ref.watch(hijriServiceProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Text('${dt.fullDate(day)} · ${hijri.format(day, context.lang)}', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        for (final h in holidays)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pill(label: l.holidayLabel(h.id), color: Brand.weekend, icon: Icons.star_rounded),
          ),
        if (occs.isEmpty) EmptyState(icon: Icons.event_available, message: l.noEvents),
        for (final o in occs) EventListTile(occurrence: o, draggable: true),
        if (occs.isNotEmpty)
          Text(l.dragHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// Upcoming 30 days grouped by day.
class AgendaView extends ConsumerWidget {
  const AgendaView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final from = ref.watch(selectedDateProvider);
    final to = from.add(const Duration(days: 30));
    final occs = ref.watch(occurrencesProvider((from, to)));
    final holidays = ref.watch(holidaysByDayProvider(from.year));
    final dt = DateText.of(context);
    final l = context.l10n;
    final today = ref.watch(clockProvider)();

    final days = <DateTime, List<EventOccurrence>>{};
    for (final o in occs) {
      final d = DateTime(o.start.year, o.start.month, o.start.day);
      (days[d.isBefore(from) ? from : d] ??= []).add(o);
    }
    for (final h in holidays.keys.where((d) => !d.isBefore(from) && d.isBefore(to))) {
      days.putIfAbsent(h, () => []);
    }
    final keys = days.keys.toList()..sort();
    if (keys.isEmpty) return EmptyState(icon: Icons.event_available, message: l.noEvents);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final d = keys[i];
        final isToday = d.year == today.year && d.month == today.month && d.day == today.day;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Row(children: [
              Text(isToday ? '${l.today} · ${dt.weekdayDayMonth(d)}' : dt.weekdayDayMonth(d),
                  style: TextStyle(fontWeight: FontWeight.w700, color: d.weekday >= 6 ? Brand.weekend : null)),
              const SizedBox(width: 8),
              for (final h in holidays[d] ?? const [])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Pill(label: l.holidayLabel(h.id), color: Brand.weekend),
                ),
            ]),
          ),
          for (final o in days[d]!) EventListTile(occurrence: o),
        ]);
      },
    );
  }
}
