import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/task_item.dart';
import '../../data/repositories/providers.dart';
import '../../services/quick_add_parser.dart';
import '../events/event_actions.dart';

Future<void> showQuickAdd(BuildContext context, {bool startWithVoice = false}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => QuickAddSheet(startWithVoice: startWithVoice),
    );

/// Voice & natural-language quick add. Parses as you type/speak and shows
/// what was understood (title, date/time, category, repeat) before saving.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, this.startWithVoice = false});
  final bool startWithVoice;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final _text = TextEditingController();
  QuickAddResult? _result;
  bool _listening = false;
  late final _voice = ref.read(voiceInputProvider);

  @override
  void initState() {
    super.initState();
    _voice; // capture before dispose
    _text.addListener(_parse);
    if (widget.startWithVoice) WidgetsBinding.instance.addPostFrameCallback((_) => _toggleVoice());
  }

  @override
  void dispose() {
    _voice.stop();
    _text.dispose();
    super.dispose();
  }

  void _parse() {
    final t = _text.text.trim();
    setState(() => _result = t.isEmpty ? null : ref.read(quickAddParserProvider).parse(t, now: ref.read(clockProvider)()));
  }

  Future<void> _toggleVoice() async {
    final voice = _voice;
    if (_listening) {
      await voice.stop();
      setState(() => _listening = false);
      return;
    }
    Haptics.tap();
    final ok = await voice.listen(
      languageCode: context.lang,
      onResult: (text, isFinal) {
        if (!mounted) return;
        _text.text = text;
        _text.selection = TextSelection.collapsed(offset: text.length);
        if (isFinal) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.voiceUnavailable)));
      return;
    }
    setState(() => _listening = true);
  }

  void _saveEvent() {
    final r = _result;
    if (r == null || r.start == null) return;
    final l = context.l10n;
    final title = r.title.isEmpty ? l.untitled : r.title;
    final event = CalendarEvent(
      id: newId(),
      title: title,
      start: r.start!,
      end: r.end!,
      allDay: r.allDay,
      category: r.category,
      kind: r.kind,
      recurrence: r.recurrence,
      reminderMinutes: r.kind == ReminderKind.birthday ? const [1440] : const [10],
      persistentAlarm: r.kind == ReminderKind.medication,
    );
    // Same conflict warning as the full editor.
    final sameDay = ref.read(dayOccurrencesProvider(event.start));
    final conflicts = event.allDay ? const <EventOccurrence>[] : ref.read(conflictDetectorProvider).conflictsWith(event.start, event.end, sameDay);
    ref.read(eventsProvider.notifier).upsert(event);
    Haptics.success();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(conflicts.isEmpty ? l.eventAdded(title) : '${l.conflictTitle}: ${conflicts.map((c) => c.event.title).join(', ')}'),
      action: SnackBarAction(label: l.edit, onPressed: () => openEventEditor(context, occurrence: EventOccurrence(event, event.start, event.end))),
    ));
  }

  void _saveTask() {
    final r = _result;
    if (r == null) return;
    final l = context.l10n;
    final title = r.title.isEmpty ? l.untitled : r.title;
    ref.read(tasksProvider.notifier).upsert(TaskItem(
          id: newId(),
          title: title,
          due: r.start ?? (r.date == null ? null : DateTime(r.date!.year, r.date!.month, r.date!.day, 18)),
          category: r.categoryDetected ? r.category : EventCategory.work,
          estimateMinutes: r.durationMinutes ?? 30,
        ));
    Haptics.success();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.eventAdded(title))));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final r = _result;
    final scheme = Theme.of(context).colorScheme;

    String when() {
      if (r == null || r.start == null) return l.parsedNoDate;
      final s = r.start!;
      if (r.allDay) return '${dt.weekdayDayMonth(s)} · ${l.allDay}';
      return '${dt.weekdayDayMonth(s)} · ${dt.timeRange(s, r.end!)}';
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.quickAdd, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _text,
              autofocus: !widget.startWithVoice,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => r?.start != null ? _saveEvent() : _saveTask(),
              decoration: InputDecoration(hintText: _listening ? l.voiceListening : l.quickAddHint),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _listening ? [BoxShadow(color: Brand.weekend.withValues(alpha: 0.5), blurRadius: 16, spreadRadius: 2)] : null,
            ),
            child: IconButton.filled(
              iconSize: 28,
              style: IconButton.styleFrom(backgroundColor: _listening ? Brand.weekend : scheme.primary, minimumSize: const Size(56, 56)),
              tooltip: l.voiceTip,
              onPressed: _toggleVoice,
              icon: Icon(_listening ? Icons.stop : Icons.mic),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: r == null
              ? Text(l.voiceTip, style: TextStyle(color: scheme.onSurfaceVariant))
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.title.isEmpty ? l.untitled : r.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 8),
                      Row(children: [
                        Icon(Icons.schedule, size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(child: Text(when())),
                      ]),
                      const SizedBox(height: 8),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        Pill(label: l.categoryLabel(r.category), color: context.categoryColor(r.category), icon: categoryIcon(r.category)),
                        if (r.kind != ReminderKind.general) Pill(label: l.kindLabel(r.kind), color: scheme.primary, icon: kindIcon(r.kind)),
                        if (r.recurrence != null) Pill(label: l.recurrenceLabel(r.recurrence), color: Brand.lime, icon: Icons.repeat),
                      ]),
                    ]),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: r == null ? null : _saveTask,
              icon: const Icon(Icons.task_alt),
              label: Text(l.createTask),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: r?.start == null ? null : _saveEvent,
              icon: const Icon(Icons.event_available),
              label: Text(l.createEvent),
            ),
          ),
        ]),
      ]),
    );
  }
}
