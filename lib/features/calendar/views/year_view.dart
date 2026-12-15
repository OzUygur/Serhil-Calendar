import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/common.dart';
import '../../../data/repositories/providers.dart';
import '../../goals/goal_actions.dart';
import 'month_view.dart';

/// Year planner modelled on the printed 2027 Uyghur calendar: a big year
/// title, twelve month cards, and the "Goals I want to reach this year" box.
class YearView extends ConsumerWidget {
  const YearView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(selectedDateProvider).year;
    final dt = DateText.of(context);
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final goals = ref.watch(goalsProvider).where((g) => g.targetDate == null || g.targetDate!.year == year).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      children: [
        Center(child: YearWordmark(year: year)),
        Center(child: Text(l.yearPlanner, style: TextStyle(color: scheme.onSurfaceVariant))),
        Center(child: Container(width: 140, height: 4, margin: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: Brand.lime, borderRadius: BorderRadius.circular(2)))),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.86,
          children: [
            for (var m = 1; m <= 12; m++)
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    ref.read(selectedDateProvider.notifier).set(DateTime(year, m, 1));
                    ref.read(calendarViewProvider.notifier).set(CalendarViewType.month);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: Text(dt.monthName(m), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))),
                        Text('$m', style: const TextStyle(color: Brand.skyDeep, fontSize: 10, fontWeight: FontWeight.w700)),
                      ]),
                      Container(height: 1.5, color: Brand.lime, margin: const EdgeInsets.symmetric(vertical: 3)),
                      // Scale the mini grid down to fit the tile on narrow phones / large text.
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topCenter,
                            child: SizedBox(width: box.maxWidth, child: MonthGrid(month: DateTime(year, m), mini: true)),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.yearGoalsHeading, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary, fontSize: 16)),
              const SizedBox(height: 8),
              for (final g in goals)
                InkWell(
                  onTap: () => openGoalDetail(context, g.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Brand.sky.withValues(alpha: 0.8), style: BorderStyle.solid))),
                    child: Row(children: [
                      Icon(categoryIcon(g.category), size: 18, color: context.categoryColor(g.category)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(g.title)),
                      SizedBox(width: 70, child: ProgressBar(value: ref.watch(goalProgressProvider(g.id)), color: Brand.lime)),
                    ]),
                  ),
                ),
              for (var i = goals.length; i < 4; i++)
                InkWell(
                  onTap: () => openGoalEditor(context),
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Brand.sky.withValues(alpha: 0.6)))),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}
