import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/calendar_event.dart';
import '../../data/models/recurrence.dart';
import '../../data/repositories/providers.dart';
import 'event_actions.dart';

/// Create / edit an event: time, category, type, recurrence presets,
/// reminders, alarm sound, persistent alarm, location & travel mode, shared
/// calendar. Saving checks for conflicts and offers to find a free slot.
class EventEditorSheet extends ConsumerStatefulWidget {
  const EventEditorSheet({super.key, this.occurrence, this.template});
  final EventOccurrence? occurrence;
  final CalendarEvent? template;

  @override
  ConsumerState<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends ConsumerState<EventEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _place;
  late DateTime _start;
  late DateTime _end;
  late bool _allDay;
  late EventCategory _category;
  late ReminderKind _kind;
  RecurrenceRule? _rule;
  late Set<int> _reminders;
  late AlarmSound _sound;
  late bool _persistent;
  late TravelMode _travel;
  String? _calendarId;
  double? _lat, _lng;

  bool get _editing => widget.occurrence != null;

  static const _reminderOptions = [0, 5, 10, 15, 30, 60, 1440];

  @override
  void initState() {
    super.initState();
    final occ = widget.occurrence;
    final e = occ?.event ?? widget.template;
    final now = DateTime.now();
    final defaultStart = DateTime(now.year, now.month, now.day, now.hour + 1);
    _title = TextEditingController(text: e?.title ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _place = TextEditingController(text: e?.location?.name ?? '');
    _start = occ?.start ?? e?.start ?? defaultStart;
    _end = occ?.end ?? e?.end ?? _start.add(const Duration(hours: 1));
    _allDay = e?.allDay ?? false;
    _category = e?.category ?? EventCategory.personal;
    _kind = e?.kind ?? ReminderKind.general;
    _rule = e?.recurrence;
    _reminders = {...?e?.reminderMinutes};
    if (e == null) _reminders = {10};
    _sound = e?.alarmSound ?? AlarmSound.systemDefault;
    _persistent = e?.persistentAlarm ?? false;
    _travel = e?.travelMode ?? TravelMode.driving;
    _calendarId = e?.calendarId;
    _lat = e?.location?.latitude;
    _lng = e?.location?.longitude;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool start) async {
    final current = start ? _start : _end;
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    setState(() {
      final picked = DateTime(d.year, d.month, d.day, current.hour, current.minute);
      if (start) {
        final dur = _end.difference(_start);
        _start = picked;
        _end = picked.add(dur);
      } else {
        _end = picked.isAfter(_start) ? picked : _start.add(const Duration(hours: 1));
      }
    });
  }

  Future<void> _pickTime(bool start) async {
    final current = start ? _start : _end;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(current));
    if (t == null || !mounted) return;
    setState(() {
      final picked = DateTime(current.year, current.month, current.day, t.hour, t.minute);
      if (start) {
        final dur = _end.difference(_start);
        _start = picked;
        _end = picked.add(dur);
      } else {
        _end = picked.isAfter(_start) ? picked : _start.add(const Duration(minutes: 30));
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    final p = await ref.read(locationServiceProvider).current();
    if (!mounted) return;
    if (p == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.permissionDenied)));
      return;
    }
    setState(() {
      _lat = p.latitude;
      _lng = p.longitude;
      if (_place.text.isEmpty) _place.text = '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}';
    });
  }

  CalendarEvent _build() {
    final base = widget.occurrence?.event;
    final start = _allDay ? DateTime(_start.year, _start.month, _start.day) : _start;
    final end = _allDay ? DateTime(_end.year, _end.month, _end.day + 1) : _end;
    return CalendarEvent(
      id: base?.id ?? newId(),
      title: _title.text.trim().isEmpty ? context.l10n.untitled : _title.text.trim(),
      notes: _notes.text.trim(),
      start: start,
      end: end.isAfter(start) ? end : start.add(const Duration(minutes: 30)),
      allDay: _allDay,
      category: _category,
      kind: _kind,
      recurrence: _rule,
      exceptions: base?.exceptions ?? const [],
      seriesId: base?.seriesId,
      originalStart: base?.originalStart,
      reminderMinutes: (_reminders.toList()..sort()),
      alarmSound: _sound,
      persistentAlarm: _persistent,
      location: _place.text.trim().isEmpty ? null : EventLocation(name: _place.text.trim(), latitude: _lat, longitude: _lng),
      travelMode: _travel,
      calendarId: _calendarId,
      externalId: base?.externalId,
    );
  }

  Future<void> _save() async {
    final l = context.l10n;
    final event = _build();

    // Conflict detection against everything on that day.
    if (!event.allDay) {
      final sameDay = ref.read(dayOccurrencesProvider(event.start));
      final conflicts = ref.read(conflictDetectorProvider).conflictsWith(
            event.start,
            event.end,
            sameDay,
            ignoreEventId: widget.occurrence?.event.id ?? event.id,
          );
      if (conflicts.isNotEmpty) {
        Haptics.heavy();
        final choice = await showDialog<String>(
          context: context,
          builder: (c) => AlertDialog(
            icon: const Icon(Icons.warning_amber_rounded),
            title: Text(l.conflictTitle),
            content: Text(l.conflictBody(conflicts.map((o) => '${o.event.title} (${DateText.of(c).timeRange(o.start, o.end)})').join('\n'))),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
              TextButton(onPressed: () => Navigator.pop(c, 'slot'), child: Text(l.findFreeSlot)),
              FilledButton(onPressed: () => Navigator.pop(c, 'save'), child: Text(l.saveAnyway)),
            ],
          ),
        );
        if (choice == null || !mounted) return;
        if (choice == 'slot') {
          final from = event.start.isAfter(DateTime.now()) ? DateTime(event.start.year, event.start.month, event.start.day) : DateTime.now();
          final busy = ref.read(occurrencesProvider((from, from.add(const Duration(days: 7)))))
              .where((o) => o.event.id != event.id)
              .toList();
          final blocks = ref.read(autoSchedulerProvider).freeBlocks(from, busy);
          final fit = blocks.where((b) => b.length >= event.duration && !b.start.isBefore(from)).firstOrNull;
          if (fit == null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.noFreeSlot)));
            return;
          }
          setState(() {
            _start = fit.start;
            _end = fit.start.add(event.duration);
          });
          Haptics.success();
          return; // let the user review the new time
        }
      }
    }

    if (!mounted) return;
    final notifier = ref.read(eventsProvider.notifier);
    final occ = widget.occurrence;
    if (occ == null) {
      notifier.upsert(event);
    } else if (occ.event.isRecurring) {
      final scope = await askRecurringScope(context);
      if (scope == null) return;
      // Changing the rule itself only makes sense for the whole series.
      notifier.updateOccurrence(occ, event, thisOnly: scope && event.recurrence == occ.event.recurrence);
    } else {
      notifier.updateOccurrence(occ, event, thisOnly: true);
    }
    Haptics.success();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final calendars = ref.watch(calendarsProvider).where((c) => c.canEdit).toList();
    final repeatOptions = <RecurrenceRule?>[
      null,
      RecurrenceRule.daily,
      RecurrenceRule.weekdaysOnly,
      RecurrenceRule(frequency: RecurrenceFrequency.weekly, weekdays: [_start.weekday]),
      RecurrenceRule.monthly,
      RecurrenceRule.yearly,
    ];
    final selectedRepeat = _rule == null
        ? 0
        : _rule!.isWeekdaysPreset
            ? 2
            : switch (_rule!.frequency) {
                RecurrenceFrequency.daily => 1,
                RecurrenceFrequency.weekly => 3,
                RecurrenceFrequency.monthly => 4,
                RecurrenceFrequency.yearly => 5,
              };

    Widget dateTimeRow(String label, DateTime value, bool start) => Row(children: [
          SizedBox(width: 92, child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
          Expanded(
            child: OutlinedButton(onPressed: () => _pickDate(start), child: Text(dt.weekdayDayMonth(value), overflow: TextOverflow.ellipsis)),
          ),
          if (!_allDay) ...[
            const SizedBox(width: 8),
            OutlinedButton(onPressed: () => _pickTime(start), child: Text(dt.time(value))),
          ],
        ]);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(children: [
              Expanded(child: Text(_editing ? l.editEvent : l.newEvent, style: Theme.of(context).textTheme.titleLarge)),
              FilledButton(onPressed: _save, child: Text(l.save)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: !_editing,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(hintText: l.title, prefixIcon: Icon(kindIcon(_kind))),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.allDay),
              value: _allDay,
              onChanged: (v) => setState(() => _allDay = v),
            ),
            dateTimeRow(l.starts, _start, true),
            const SizedBox(height: 8),
            dateTimeRow(l.ends, _end, false),
            const SizedBox(height: 16),
            Text(l.category, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final c in EventCategory.values)
                ChoiceChip(
                  avatar: Icon(categoryIcon(c), size: 16, color: context.categoryColor(c)),
                  label: Text(l.categoryLabel(c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<ReminderKind>(
              initialValue: _kind,
              decoration: InputDecoration(labelText: l.eventType),
              items: [
                for (final k in ReminderKind.values)
                  DropdownMenuItem(value: k, child: Row(children: [Icon(kindIcon(k), size: 18), const SizedBox(width: 8), Text(l.kindLabel(k))])),
              ],
              onChanged: (k) => setState(() {
                _kind = k ?? _kind;
                if (_kind == ReminderKind.birthday) {
                  _allDay = true;
                  _rule = RecurrenceRule.yearly;
                }
                if (_kind == ReminderKind.medication) _persistent = true;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: selectedRepeat,
              decoration: InputDecoration(labelText: l.repeat, prefixIcon: const Icon(Icons.repeat)),
              items: [
                for (var i = 0; i < repeatOptions.length; i++)
                  DropdownMenuItem(value: i, child: Text(l.recurrenceLabel(repeatOptions[i]))),
              ],
              onChanged: (i) => setState(() {
                // Keep a custom weekly pattern (e.g. Mon + Wed classes) unless the user picks another preset.
                if (i == 3 && _rule?.frequency == RecurrenceFrequency.weekly && !_rule!.isWeekdaysPreset) return;
                _rule = repeatOptions[i ?? 0];
              }),
            ),
            const SizedBox(height: 16),
            Text(l.reminders, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final m in _reminderOptions)
                FilterChip(
                  label: Text(l.reminderLabel(m)),
                  selected: _reminders.contains(m),
                  onSelected: (v) => setState(() => v ? _reminders.add(m) : _reminders.remove(m)),
                ),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<AlarmSound>(
              initialValue: _sound,
              decoration: InputDecoration(labelText: l.alarmSound, prefixIcon: const Icon(Icons.music_note_outlined)),
              items: [for (final s in AlarmSound.values) DropdownMenuItem(value: s, child: Text(l.soundLabel(s)))],
              onChanged: (s) => setState(() => _sound = s ?? _sound),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.alarm),
              title: Text(l.persistentAlarm),
              subtitle: Text(l.persistentAlarmHint),
              value: _persistent,
              onChanged: (v) => setState(() => _persistent = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _place,
              decoration: InputDecoration(
                hintText: l.location,
                prefixIcon: const Icon(Icons.place_outlined),
                suffixIcon: IconButton(
                  tooltip: l.useCurrentLocation,
                  icon: Icon(_lat != null ? Icons.my_location : Icons.location_searching),
                  onPressed: _useCurrentLocation,
                ),
              ),
            ),
            if (_place.text.isNotEmpty || _lat != null) ...[
              const SizedBox(height: 8),
              SegmentedButton<TravelMode>(
                showSelectedIcon: false,
                segments: [
                  for (final m in TravelMode.values)
                    ButtonSegment(value: m, icon: Icon(travelIcon(m)), tooltip: l.travelLabel(m)),
                ],
                selected: {_travel},
                onSelectionChanged: (s) => setState(() => _travel = s.first),
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: calendars.any((c) => c.id == _calendarId) ? _calendarId : null,
              decoration: InputDecoration(labelText: l.calendar, prefixIcon: const Icon(Icons.calendar_month_outlined)),
              items: [
                DropdownMenuItem(value: null, child: Text(l.personalCalendar)),
                for (final c in calendars)
                  DropdownMenuItem(
                    value: c.id,
                    child: Row(children: [
                      CircleAvatar(radius: 6, backgroundColor: CategoryColors.byIndex(c.colorIndex, Theme.of(context).brightness)),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ]),
                  ),
              ],
              onChanged: (v) => setState(() => _calendarId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(hintText: l.notes, prefixIcon: const Icon(Icons.notes)),
            ),
          ],
        ),
      ),
    );
  }
}
