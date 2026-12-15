import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/providers.dart';
import '../habits/habit_widgets.dart';
import 'planner_widgets.dart';

/// The full paper-planner page for any day, with day-by-day navigation.
class DailyPlannerScreen extends ConsumerStatefulWidget {
  const DailyPlannerScreen({super.key, this.initialDay});
  final DateTime? initialDay;

  @override
  ConsumerState<DailyPlannerScreen> createState() => _DailyPlannerScreenState();
}

class _DailyPlannerScreenState extends ConsumerState<DailyPlannerScreen> {
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    final d = widget.initialDay ?? now;
    _day = DateTime(d.year, d.month, d.day);
  }

  void _shift(int days) {
    Haptics.tap();
    setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final now = ref.watch(clockProvider)();
    final isToday = _day.year == now.year && _day.month == now.month && _day.day == now.day;
    final settings = ref.watch(settingsProvider);
    final studyRole = settings.role == UserRole.student || settings.role == UserRole.teacher;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.dailyPlanner, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(dt.weekdayDayMonth(_day), style: Theme.of(context).textTheme.labelMedium),
        ]),
        actions: [
          IconButton(tooltip: l.previous, onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
          if (!isToday)
            TextButton(
              onPressed: () => setState(() => _day = DateTime(now.year, now.month, now.day)),
              child: Text(l.today),
            ),
          IconButton(tooltip: l.next, onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
        ],
      ),
      body: GestureDetector(
        // Swipe between days; direction follows reading order.
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() < 300) return;
          final forward = context.isRtl ? v > 0 : v < 0;
          _shift(forward ? 1 : -1);
        },
        child: ListView(
          key: ValueKey(_day),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            DayProgressCard(day: _day),
            const SizedBox(height: 12),
            if (settings.showDailyVerse) ...[VerseCard(day: _day), const SizedBox(height: 12)],
            PrioritiesCard(day: _day),
            const SizedBox(height: 12),
            HabitRingsStrip(day: _day),
            const SizedBox(height: 12),
            WaterBottleCard(day: _day),
            const SizedBox(height: 12),
            if (studyRole) ...[JournalNoteCard(day: _day, kind: JournalNoteKind.learning), const SizedBox(height: 12)],
            GratitudeCard(day: _day),
            const SizedBox(height: 12),
            JournalNoteCard(day: _day, kind: JournalNoteKind.notes),
            const SizedBox(height: 20),
            Text(
              l.dailyMotto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Brand.aqua, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
