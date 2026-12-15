import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/repositories/providers.dart';
import '../habits/habit_widgets.dart';
import '../shell/home_shell.dart';
import 'views/agenda_view.dart';
import 'views/month_view.dart';
import 'views/timeline_grid.dart';
import 'views/timetable_view.dart';
import 'views/year_view.dart';

/// Calendar with Day (timeline), Week, Timetable, Month, Agenda and Year
/// views. Horizontal swipes page through dates in the reading direction.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  static DateTime shift(DateTime d, CalendarViewType v, int delta) => switch (v) {
        CalendarViewType.day => DateTime(d.year, d.month, d.day + delta),
        CalendarViewType.week || CalendarViewType.timetable => DateTime(d.year, d.month, d.day + 7 * delta),
        CalendarViewType.month => DateTime(d.year, d.month + delta, 1),
        CalendarViewType.agenda => DateTime(d.year, d.month, d.day + 7 * delta),
        CalendarViewType.year => DateTime(d.year + delta, d.month, 1),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final view = ref.watch(calendarViewProvider);
    final date = ref.watch(selectedDateProvider);
    final hijri = ref.watch(hijriServiceProvider);
    final showHijri = ref.watch(settingsProvider).showHijri;

    void go(int delta) {
      Haptics.tap();
      ref.read(selectedDateProvider.notifier).set(shift(date, view, delta));
    }

    final title = switch (view) {
      CalendarViewType.day => dt.weekdayDayMonth(date),
      CalendarViewType.year => '${date.year}',
      _ => dt.monthYear(date),
    };

    final body = switch (view) {
      CalendarViewType.day => Column(children: [
          HabitRingsStrip(day: date),
          AllDayStrip(day: date),
          const Divider(),
          Expanded(child: TimelineGrid(key: ValueKey('day-$date'), days: [date])),
        ]),
      CalendarViewType.week => _WeekBody(date: date),
      CalendarViewType.timetable => const TimetableView(),
      CalendarViewType.month => const MonthView(),
      CalendarViewType.agenda => const AgendaView(),
      CalendarViewType.year => const YearView(),
    };

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        titleSpacing: 0,
        title: InkWell(
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
            if (d != null) ref.read(selectedDateProvider.notifier).set(d);
          },
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            if (showHijri && view != CalendarViewType.year)
              Text(hijri.format(date, context.lang), style: Theme.of(context).textTheme.labelSmall),
          ]),
        ),
        actions: [
          IconButton(tooltip: l.previous, onPressed: () => go(-1), icon: const Icon(Icons.chevron_left)),
          TextButton(
            onPressed: () {
              final n = ref.read(clockProvider)();
              ref.read(selectedDateProvider.notifier).set(DateTime(n.year, n.month, n.day));
            },
            child: Text(l.today),
          ),
          IconButton(tooltip: l.next, onPressed: () => go(1), icon: const Icon(Icons.chevron_right)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final v in CalendarViewType.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(switch (v) {
                        CalendarViewType.day => l.viewDay,
                        CalendarViewType.week => l.viewWeek,
                        CalendarViewType.timetable => l.viewTimetable,
                        CalendarViewType.month => l.viewMonth,
                        CalendarViewType.agenda => l.viewAgenda,
                        CalendarViewType.year => l.viewYear,
                      }),
                      selected: v == view,
                      onSelected: (_) {
                        Haptics.tap();
                        ref.read(calendarViewProvider.notifier).set(v);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: GestureDetector(
        // Swipe to page; "forward" follows the reading direction.
        onHorizontalDragEnd: view == CalendarViewType.day || view == CalendarViewType.month
            ? (d) {
                final v = d.primaryVelocity ?? 0;
                if (v.abs() < 300) return;
                final forward = context.isRtl ? v > 0 : v < 0;
                go(forward ? 1 : -1);
              }
            : null,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(key: ValueKey('$view'), child: body),
        ),
      ),
    );
  }
}

class _WeekBody extends ConsumerWidget {
  const _WeekBody({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monday = DateTime(date.year, date.month, date.day - (date.weekday - 1));
    final days = [for (var i = 0; i < 7; i++) monday.add(Duration(days: i))];
    final dt = DateText.of(context);
    final today = ref.watch(clockProvider)();
    final scheme = Theme.of(context).colorScheme;
    return Column(children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 52),
        child: Row(children: [
          for (final d in days)
            Expanded(
              child: InkWell(
                onTap: () {
                  ref.read(selectedDateProvider.notifier).set(d);
                  ref.read(calendarViewProvider.notifier).set(CalendarViewType.day);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(children: [
                    Text(dt.weekdayShort(d), style: TextStyle(fontSize: 11, color: d.weekday >= 6 ? Brand.weekend : scheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: d.day == today.day && d.month == today.month && d.year == today.year ? scheme.primary : Colors.transparent,
                      child: Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: d.day == today.day && d.month == today.month && d.year == today.year ? scheme.onPrimary : (d.weekday >= 6 ? Brand.weekend : scheme.onSurface),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      const Divider(),
      Expanded(child: TimelineGrid(key: ValueKey('week-$monday'), days: days, hourHeight: 52)),
    ]);
  }
}
