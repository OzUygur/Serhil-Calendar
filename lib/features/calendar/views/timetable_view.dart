import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/calendar_event.dart';
import '../../../data/models/recurrence.dart';
import '../../../data/repositories/providers.dart';
import '../../events/event_actions.dart';
import 'timeline_grid.dart';

/// A school period (start hour/minute and length).
class Period {
  const Period(this.hour, this.minute, this.minutes);
  final int hour;
  final int minute;
  final int minutes;
  int get startMinutes => hour * 60 + minute;
}

const defaultPeriods = [
  Period(8, 0, 45),
  Period(9, 0, 45),
  Period(10, 0, 45),
  Period(11, 0, 45),
  Period(13, 0, 45),
  Period(14, 0, 45),
  Period(15, 0, 45),
  Period(16, 0, 45),
];

/// Weekly class timetable grid (periods × weekdays) for teachers and
/// students. Tap an empty cell to add a weekly class; drag a class to another
/// cell to move it.
class TimetableView extends ConsumerWidget {
  const TimetableView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDateProvider);
    final monday = DateTime(selected.year, selected.month, selected.day - (selected.weekday - 1));
    final occs = ref.watch(occurrencesProvider((monday, monday.add(const Duration(days: 7))))).where((o) => !o.event.allDay).toList();
    final hasSaturday = occs.any((o) => o.start.weekday == DateTime.saturday);
    final days = hasSaturday ? 6 : 5;
    final dt = DateText.of(context);
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    EventOccurrence? at(int dayIndex, Period p) {
      for (final o in occs) {
        if (o.start.weekday != dayIndex + 1) continue;
        final m = o.start.hour * 60 + o.start.minute;
        if ((m - p.startMinutes).abs() < 30) return o;
      }
      return null;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
      child: Column(children: [
        Row(children: [
          const SizedBox(width: 56),
          for (var d = 0; d < days; d++)
            Expanded(
              child: Center(
                child: Column(children: [
                  Text(dt.weekdayShortNames()[d], style: TextStyle(fontWeight: FontWeight.w700, color: d >= 5 ? Brand.weekend : null)),
                  Text('${monday.add(Duration(days: d)).day}', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 6),
        for (var p = 0; p < defaultPeriods.length; p++)
          Row(children: [
            SizedBox(
              width: 56,
              child: Column(children: [
                Text(l.period(p + 1), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                Text(dt.time(DateTime(2027, 1, 1, defaultPeriods[p].hour, defaultPeriods[p].minute)),
                    style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
              ]),
            ),
            for (var d = 0; d < days; d++)
              Expanded(
                child: _Cell(
                  occurrence: at(d, defaultPeriods[p]),
                  day: monday.add(Duration(days: d)),
                  period: defaultPeriods[p],
                ),
              ),
          ]),
      ]),
    );
  }
}

class _Cell extends ConsumerWidget {
  const _Cell({required this.occurrence, required this.day, required this.period});
  final EventOccurrence? occurrence;
  final DateTime day;
  final Period period;

  DateTime get _start => DateTime(day.year, day.month, day.day, period.hour, period.minute);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final o = occurrence;
    final cell = Container(
      height: 64,
      margin: const EdgeInsets.all(2),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: o == null ? scheme.surfaceContainerLow : context.categoryColor(o.event.category).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: o == null ? Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)) : null,
      ),
      child: o == null
          ? Icon(Icons.add, size: 16, color: scheme.outlineVariant)
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // "Physics · 8B" → one line per part, each shrunk to fit so words never break mid-word.
              for (final part in o.event.title.split(' · ').take(2))
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(part, maxLines: 1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.15)),
                ),
              const Spacer(),
              if (o.event.location != null)
                Text(o.event.location!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9.5, color: scheme.onSurfaceVariant)),
            ]),
    );

    final interactive = DragTarget<TimelineDrag>(
      onAcceptWithDetails: (d) {
        final data = d.data;
        if (data is DragOccurrence) moveOccurrence(context, ref, data.occurrence, _start);
      },
      builder: (context, candidates, _) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Haptics.tap();
          if (o != null) {
            showEventDetails(context, o);
          } else {
            openEventEditor(
              context,
              template: CalendarEvent(
                id: newId(),
                title: '',
                start: _start,
                end: _start.add(Duration(minutes: period.minutes)),
                category: EventCategory.study,
                kind: ReminderKind.classPeriod,
                recurrence: RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [day.weekday]),
                reminderMinutes: const [5],
              ),
            );
          }
        },
        child: candidates.isEmpty ? cell : Opacity(opacity: 0.6, child: cell),
      ),
    );
    if (o == null) return interactive;
    return LongPressDraggable<TimelineDrag>(
      data: DragOccurrence(o),
      onDragStarted: Haptics.drag,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 72, height: 60, child: Center(child: Text(o.event.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)))),
      ),
      child: interactive,
    );
  }
}
