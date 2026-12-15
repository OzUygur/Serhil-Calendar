import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/hijri_service.dart';
import '../../events/event_actions.dart';
import 'agenda_view.dart';
import 'timeline_grid.dart';

/// Holidays for the years on screen, keyed by day.
final holidaysByDayProvider = Provider.family<Map<DateTime, List<Holiday>>, int>((ref, year) {
  final regions = {HolidayRegion.islamic, HolidayRegion.uyghur, HolidayRegion.turkey, HolidayRegion.international};
  final out = <DateTime, List<Holiday>>{};
  for (final y in [year - 1, year, year + 1]) {
    for (final h in ref.watch(holidayServiceProvider).holidaysFor(y, regions)) {
      (out[DateTime(h.date.year, h.date.month, h.date.day)] ??= []).add(h);
    }
  }
  return out;
});

/// Month grid styled after the printed 2027 Uyghur calendar: Monday first,
/// weekends in rose, Hijri day under each date, event dots, holidays.
/// Drag an event from the list below onto another day to move it.
class MonthView extends ConsumerWidget {
  const MonthView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDateProvider);
    return Column(children: [
      MonthGrid(month: DateTime(selected.year, selected.month), selected: selected),
      const Divider(),
      Expanded(child: AgendaDayList(day: selected)),
    ]);
  }
}

class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, required this.month, this.selected, this.mini = false, this.onTapDay});
  final DateTime month;
  final DateTime? selected;
  final bool mini;
  final void Function(DateTime day)? onTapDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dt = DateText.of(context);
    final settings = ref.watch(settingsProvider);
    final hijri = ref.watch(hijriServiceProvider);
    final today = ref.watch(clockProvider)();
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime(month.year, month.month, 1);
    final leading = first.weekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((leading + daysInMonth) / 7).ceil();
    final gridStart = first.subtract(Duration(days: leading));
    final gridEnd = gridStart.add(Duration(days: rows * 7));
    final occs = mini ? const [] : ref.watch(occurrencesProvider((gridStart, gridEnd)));
    final holidays = ref.watch(holidaysByDayProvider(month.year));

    final header = Row(children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: Center(
            child: Text(
              dt.weekdayShortNames()[i],
              style: TextStyle(
                fontSize: mini ? 9 : 12,
                fontWeight: FontWeight.w600,
                color: i >= 5 ? Brand.weekend : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
    ]);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mini ? 4 : 8),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        header,
        if (!mini) Container(height: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: Brand.lime),
        for (var r = 0; r < rows; r++)
          Row(children: [
            for (var c = 0; c < 7; c++)
              Expanded(child: Builder(builder: (context) {
                final day = gridStart.add(Duration(days: r * 7 + c));
                final inMonth = day.month == month.month;
                if (mini && !inMonth) return const SizedBox(height: 16);
                final isToday = day.year == today.year && day.month == today.month && day.day == today.day;
                final isSelected = selected != null && day.year == selected!.year && day.month == selected!.month && day.day == selected!.day;
                final dayHolidays = holidays[DateTime(day.year, day.month, day.day)] ?? const [];
                final weekend = c >= 5 || dayHolidays.isNotEmpty;
                final dayOccs = occs.where((o) => o.start.isBefore(day.add(const Duration(days: 1))) && o.end.isAfter(day)).toList();
                final numberColor = !inMonth
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.35)
                    : isSelected
                        ? scheme.onPrimary
                        : weekend
                            ? Brand.weekend
                            : scheme.onSurface;

                final cell = Container(
                  height: mini ? 16 : 54,
                  margin: EdgeInsets.all(mini ? 0 : 1.5),
                  decoration: mini
                      ? null
                      : BoxDecoration(
                          color: isSelected ? scheme.primary : (isToday ? scheme.primaryContainer.withValues(alpha: 0.5) : null),
                          borderRadius: BorderRadius.circular(12),
                        ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: mini ? 9 : 15,
                        fontWeight: isToday || !mini ? FontWeight.w700 : FontWeight.w500,
                        color: mini && isToday ? scheme.primary : numberColor,
                      ),
                      strutStyle: StrutStyle(fontSize: mini ? 9 : 15, height: 1.0, forceStrutHeight: true),
                    ),
                    if (!mini && settings.showHijri)
                      Text(
                        '${hijri.fromGregorian(day).day}',
                        style: TextStyle(fontSize: 9, color: isSelected ? scheme.onPrimary.withValues(alpha: 0.8) : scheme.onSurfaceVariant),
                        strutStyle: const StrutStyle(fontSize: 9, height: 1.0, forceStrutHeight: true),
                      ),
                    if (!mini)
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        if (dayHolidays.isNotEmpty) const Icon(Icons.star_rounded, size: 8, color: Brand.weekend),
                        for (final o in dayOccs.take(3))
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                            decoration: BoxDecoration(color: context.categoryColor(o.event.category), shape: BoxShape.circle),
                          ),
                      ]),
                  ])),
                );
                if (mini) return cell;
                return DragTarget<TimelineDrag>(
                  onAcceptWithDetails: (d) {
                    final data = d.data;
                    if (data is DragOccurrence) {
                      final o = data.occurrence;
                      moveOccurrence(context, ref, o, DateTime(day.year, day.month, day.day, o.start.hour, o.start.minute));
                    }
                  },
                  builder: (context, candidates, _) => InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Haptics.tap();
                      if (onTapDay != null) {
                        onTapDay!(day);
                      } else {
                        ref.read(selectedDateProvider.notifier).set(day);
                      }
                    },
                    child: candidates.isEmpty
                        ? cell
                        : DecoratedBox(
                            decoration: BoxDecoration(border: Border.all(color: scheme.primary, width: 2), borderRadius: BorderRadius.circular(12)),
                            child: cell,
                          ),
                  ),
                );
              })),
          ]),
      ]),
    );
  }
}
