import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/common.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/providers.dart';
import '../shell/home_shell.dart';

class DayStat {
  const DayStat(this.day, this.planned, this.completed);
  final DateTime day;
  final int planned;
  final int completed;
}

/// Planned (due or scheduled that day) vs completed tasks, last 7 days.
final plannedVsCompletedProvider = Provider<List<DayStat>>((ref) {
  final now = ref.watch(clockProvider)();
  final tasks = ref.watch(tasksProvider);
  bool same(DateTime? a, DateTime b) => a != null && a.year == b.year && a.month == b.month && a.day == b.day;
  return [
    for (var i = 6; i >= 0; i--)
      () {
        final d = DateTime(now.year, now.month, now.day - i);
        final planned = tasks.where((t) => same(t.due, d) || same(t.scheduledStart, d) || same(t.completedAt, d)).length;
        final completed = tasks.where((t) => t.done && same(t.completedAt, d)).length;
        return DayStat(d, planned, completed);
      }(),
  ];
});

/// Scheduled hours per category for the current week (events + scheduled tasks).
final categoryHoursProvider = Provider<Map<EventCategory, double>>((ref) {
  final now = ref.watch(clockProvider)();
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  final sunday = monday.add(const Duration(days: 7));
  final out = {for (final c in EventCategory.values) c: 0.0};
  for (final o in ref.watch(occurrencesProvider((monday, sunday)))) {
    if (o.event.allDay) continue;
    out[o.event.category] = out[o.event.category]! + o.end.difference(o.start).inMinutes / 60;
  }
  for (final t in ref.watch(tasksProvider)) {
    final s = t.scheduledStart;
    if (s == null || s.isBefore(monday) || !s.isBefore(sunday)) continue;
    out[t.category] = out[t.category]! + t.estimateMinutes / 60;
  }
  return out;
});

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  bool _table = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stats = ref.watch(plannedVsCompletedProvider);
    final hours = ref.watch(categoryHoursProvider);
    final goals = ref.watch(goalsProvider);
    final habits = ref.watch(habitsProvider);
    final tasks = ref.watch(tasksProvider);
    final now = ref.watch(clockProvider)();
    final planned = stats.fold<int>(0, (s, d) => s + d.planned);
    final completed = stats.fold<int>(0, (s, d) => s + d.completed);
    final totalHours = hours.values.fold<double>(0, (a, b) => a + b);
    final focus = tasks.fold<int>(0, (s, t) => s + t.focusSessions);

    return Scaffold(
      appBar: AppBar(
        // Opened from the drawer: back arrow; as a root screen: the menu.
        leading: ModalRoute.of(context)?.canPop == true ? null : const ShellMenuButton(),
        title: Text(l.insightsTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => setState(() => _table = !_table),
            tooltip: _table ? l.showChart : l.showTable,
            icon: Icon(_table ? Icons.bar_chart : Icons.table_rows_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        children: [
          Row(children: [
            _StatTile(label: l.completionRate, value: planned == 0 ? '—' : '${(completed / planned * 100).round()}%'),
            const SizedBox(width: 8),
            _StatTile(label: l.scheduledHours, value: l.hoursShort(totalHours.toStringAsFixed(1))),
            const SizedBox(width: 8),
            _StatTile(label: l.focusSessionsStat, value: '$focus'),
          ]),
          SectionHeader(l.plannedVsCompleted, icon: Icons.bar_chart),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              child: _table ? _PlannedTable(stats: stats) : _PlannedVsCompletedChart(stats: stats),
            ),
          ),
          SectionHeader(l.timeByCategory, icon: Icons.donut_large),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _CategoryBreakdown(hours: hours, asTable: _table),
            ),
          ),
          SectionHeader(l.goalProgress, icon: Icons.flag_outlined),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (final g in goals)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      SizedBox(width: 120, child: Text(g.title, maxLines: 2, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      Expanded(child: ProgressBar(value: ref.watch(goalProgressProvider(g.id)), color: context.categoryColor(g.category))),
                      const SizedBox(width: 8),
                      SizedBox(width: 40, child: Text('${(ref.watch(goalProgressProvider(g.id)) * 100).round()}%', textAlign: TextAlign.end)),
                    ]),
                  ),
              ]),
            ),
          ),
          SectionHeader(l.habitCompletion, icon: Icons.track_changes),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (final h in habits)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Icon(habitIcon(h.icon), size: 18),
                      const SizedBox(width: 8),
                      SizedBox(width: 104, child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Expanded(child: ProgressBar(value: h.completionRate(now), color: Brand.lime)),
                      const SizedBox(width: 8),
                      SizedBox(width: 40, child: Text('${(h.completionRate(now) * 100).round()}%', textAlign: TextAlign.end)),
                    ]),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label, maxLines: 2, style: Theme.of(context).textTheme.labelSmall),
            ]),
          ),
        ),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.items});
  final List<(Color, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 16, runSpacing: 6, children: [
        for (final (c, label) in items)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ]),
      ]);
}

/// Grouped bars: planned (slot 1) vs completed (slot 2). Bars read in the
/// text direction, so the most recent day is at the end edge.
class _PlannedVsCompletedChart extends StatelessWidget {
  const _PlannedVsCompletedChart({required this.stats});
  final List<DayStat> stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final b = Theme.of(context).brightness;
    final plannedColor = CategoryColors.byIndex(0, b);
    final doneColor = CategoryColors.byIndex(1, b);
    final scheme = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final ordered = rtl ? stats.reversed.toList() : stats;
    final maxY = ordered.fold<int>(1, (m, s) => [m, s.planned, s.completed].reduce((a, c) => a > c ? a : c)).toDouble();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Legend(items: [(plannedColor, l.planned), (doneColor, l.completed)]),
      const SizedBox(height: 12),
      SizedBox(
        height: 190,
        child: BarChart(
          BarChartData(
            maxY: maxY + 1,
            alignment: BarChartAlignment.spaceAround,
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (_) => FlLine(color: scheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 1,
                  getTitlesWidget: (v, meta) => SideTitleWidget(meta: meta, child: Text('${v.toInt()}', style: Theme.of(context).textTheme.labelSmall)),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(dt.weekdayShort(ordered[v.toInt()].day), style: Theme.of(context).textTheme.labelSmall),
                  ),
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => scheme.inverseSurface,
                getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(
                  '${dt.dayMonth(ordered[gi].day)}\n${ri == 0 ? l.planned : l.completed}: ${rod.toY.toInt()}',
                  TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < ordered.length; i++)
                BarChartGroupData(x: i, barsSpace: 2, barRods: [
                  BarChartRodData(
                    toY: ordered[i].planned.toDouble(),
                    color: plannedColor,
                    width: 10,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: ordered[i].completed.toDouble(),
                    color: doneColor,
                    width: 10,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ]),
            ],
          ),
        ),
      ),
    ]);
  }
}

class _PlannedTable extends StatelessWidget {
  const _PlannedTable({required this.stats});
  final List<DayStat> stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    return DataTable(
      columnSpacing: 24,
      headingRowHeight: 36,
      dataRowMinHeight: 32,
      dataRowMaxHeight: 36,
      columns: [DataColumn(label: Text(l.day)), DataColumn(label: Text(l.planned), numeric: true), DataColumn(label: Text(l.completed), numeric: true)],
      rows: [
        for (final s in stats)
          DataRow(cells: [DataCell(Text(dt.weekdayDayMonth(s.day))), DataCell(Text('${s.planned}')), DataCell(Text('${s.completed}'))]),
      ],
    );
  }
}

/// Donut (identity by fixed category colour) with a value legend.
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.hours, required this.asTable});
  final Map<EventCategory, double> hours;
  final bool asTable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = hours.values.fold<double>(0, (a, b) => a + b);
    final entries = hours.entries.where((e) => e.value > 0).toList();
    if (entries.isEmpty) return EmptyState(icon: Icons.donut_large, message: l.noEvents);
    final legend = Column(children: [
      for (final e in entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: context.categoryColor(e.key), borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 8),
            Expanded(child: Text(l.categoryLabel(e.key), maxLines: 1, overflow: TextOverflow.ellipsis)),
            Text(l.hoursShort(e.value.toStringAsFixed(1)), style: const TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(width: 40, child: Text('${(e.value / total * 100).round()}%', textAlign: TextAlign.end)),
          ]),
        ),
    ]);
    if (asTable) return legend;
    return Row(children: [
      SizedBox(
        width: 112,
        height: 112,
        child: PieChart(PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 30,
          startDegreeOffset: -90,
          sections: [
            for (final e in entries)
              PieChartSectionData(value: e.value, color: context.categoryColor(e.key), radius: 24, showTitle: false),
          ],
        )),
      ),
      const SizedBox(width: 12),
      Expanded(child: legend),
    ]);
  }
}
