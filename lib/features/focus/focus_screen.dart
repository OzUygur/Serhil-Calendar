import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/common.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/providers.dart';
import '../../services/notification_service.dart';

/// Pomodoro focus timer. Completed sessions are counted on the linked task
/// and in Insights.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key, this.taskId});
  final String? taskId;

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  Timer? _timer;
  bool _break = false;
  late int _remaining;
  int _sessions = 0;

  int get _total => (_break ? ref.read(settingsProvider).breakMinutes : ref.read(settingsProvider).focusMinutes) * 60;

  @override
  void initState() {
    super.initState();
    _remaining = ref.read(settingsProvider).focusMinutes * 60;
  }

  void _toggle() {
    Haptics.tap();
    if (_timer != null) {
      _timer!.cancel();
      setState(() => _timer = null);
      return;
    }
    // Make sure the end-of-session alert fires even if the screen is locked.
    final l = context.l10n;
    ref.read(notificationServiceProvider).schedule(PlannedAlert(
          key: 'focus-end',
          at: DateTime.now().add(Duration(seconds: _remaining)),
          title: l.focusTimer,
          body: _break ? l.focusSession : l.focusDone,
          sound: AlarmSound.chime,
        ));
    setState(() => _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick()));
  }

  void _tick() {
    if (_remaining > 1) {
      setState(() => _remaining--);
      return;
    }
    _timer?.cancel();
    _timer = null;
    Haptics.heavy();
    if (!_break) {
      _sessions++;
      final id = widget.taskId;
      if (id != null) {
        final t = ref.read(tasksProvider.notifier).byId(id);
        if (t != null) ref.read(tasksProvider.notifier).upsert(t.copyWith(focusSessions: t.focusSessions + 1));
      }
      Celebration.burst(context, message: context.l10n.focusCelebrate(ref.read(settingsProvider).focusMinutes));
    }
    setState(() {
      _break = !_break;
      _remaining = _total;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _remaining = _total;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final task = widget.taskId == null ? null : ref.watch(tasksProvider).where((t) => t.id == widget.taskId).firstOrNull;
    final color = _break ? Brand.lime : Theme.of(context).colorScheme.primary;
    final mm = (_remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (_remaining % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: Text(l.focusTimer)),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<bool>(
            segments: [ButtonSegment(value: false, label: Text(l.focusSession)), ButtonSegment(value: true, label: Text(l.shortBreak))],
            selected: {_break},
            onSelectionChanged: (s) {
              _timer?.cancel();
              setState(() {
                _timer = null;
                _break = s.first;
                _remaining = _total;
              });
            },
          ),
          if (!_break) ...[
            const SizedBox(height: 12),
            // Quick presets, like the paper planner's 15 / 25 / 45 minute buttons.
            Wrap(spacing: 8, children: [
              for (final m in const [15, 25, 45])
                ChoiceChip(
                  label: Text(l.focusMinutesPreset(m)),
                  selected: ref.watch(settingsProvider).focusMinutes == m,
                  onSelected: (_) {
                    _timer?.cancel();
                    ref.read(settingsProvider.notifier).update((s) => s.copyWith(focusMinutes: m));
                    setState(() {
                      _timer = null;
                      _remaining = m * 60;
                    });
                  },
                ),
            ]),
          ],
          const SizedBox(height: 32),
          ProgressRing(
            progress: 1 - _remaining / _total,
            color: color,
            size: 240,
            stroke: 14,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text('$mm:$ss', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w300, fontFeatures: [FontFeature.tabularFigures()])),
            ),
          ),
          const SizedBox(height: 16),
          if (task != null) Text(l.focusOn(task.title), style: Theme.of(context).textTheme.titleMedium),
          Text(l.sessionsToday(_sessions + (task?.focusSessions ?? 0))),
          const SizedBox(height: 24),
          Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton.outlined(tooltip: l.reset, onPressed: _reset, icon: const Icon(Icons.restart_alt)),
            const SizedBox(width: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 56)),
              onPressed: _toggle,
              icon: Icon(_timer == null ? Icons.play_arrow : Icons.pause),
              label: Text(_timer == null ? l.start : l.pause),
            ),
          ]),
        ]),
      ),
    );
  }
}
