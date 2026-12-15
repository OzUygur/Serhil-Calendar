import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/labels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/haptics.dart';
import '../../../data/models/calendar_event.dart';
import '../../../data/models/task_item.dart';
import '../../../data/repositories/providers.dart';
import '../../events/event_actions.dart';
import '../../tasks/task_actions.dart';

/// What is being dragged on the timeline.
sealed class TimelineDrag {
  const TimelineDrag();
}

class DragOccurrence extends TimelineDrag {
  const DragOccurrence(this.occurrence);
  final EventOccurrence occurrence;
}

class DragTask extends TimelineDrag {
  const DragTask(this.task);
  final TaskItem task;
}

/// Places overlapping items side by side. Returns (column, columnCount).
Map<int, (int, int)> layoutOverlaps(List<(DateTime, DateTime)> items) {
  final result = <int, (int, int)>{};
  final order = List.generate(items.length, (i) => i)..sort((a, b) => items[a].$1.compareTo(items[b].$1));
  var cluster = <int>[];
  var columnsEnd = <DateTime>[];
  DateTime? clusterEnd;

  void flush() {
    for (final i in cluster) {
      result[i] = (result[i]!.$1, columnsEnd.length);
    }
    cluster = [];
    columnsEnd = [];
  }

  for (final i in order) {
    final (s, e) = items[i];
    if (clusterEnd != null && !s.isBefore(clusterEnd)) flush();
    var col = columnsEnd.indexWhere((end) => !s.isBefore(end));
    if (col == -1) {
      col = columnsEnd.length;
      columnsEnd.add(e);
    } else {
      columnsEnd[col] = e;
    }
    result[i] = (col, 0);
    cluster.add(i);
    clusterEnd = clusterEnd == null || e.isAfter(clusterEnd) ? e : clusterEnd;
  }
  flush();
  return result;
}

/// Vertical 24-hour timeline for one (Day view) or seven (Week view) days.
/// Long-press any event or scheduled task and drag it to a new time — and,
/// in week view, a new day. Mirrors automatically in RTL.
class TimelineGrid extends ConsumerStatefulWidget {
  const TimelineGrid({super.key, required this.days, this.hourHeight = 60});
  final List<DateTime> days;
  final double hourHeight;

  @override
  ConsumerState<TimelineGrid> createState() => _TimelineGridState();
}

class _TimelineGridState extends ConsumerState<TimelineGrid> {
  final _stackKey = GlobalKey();
  late final ScrollController _scroll;
  static const _gutter = 52.0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final firstHour = (now.hour - 1).clamp(0, 16);
    _scroll = ScrollController(initialScrollOffset: (widget.days.length == 1 ? firstHour : 7) * widget.hourHeight);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _isWeek => widget.days.length > 1;

  DateTime _dropTime(Offset globalTopLeft, Size feedbackSize) {
    final box = _stackKey.currentContext!.findRenderObject()! as RenderBox;
    final local = box.globalToLocal(globalTopLeft);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final width = box.size.width;
    final colW = (width - _gutter) / widget.days.length;
    final centerX = local.dx + feedbackSize.width / 2;
    final fromStart = rtl ? width - centerX : centerX;
    final col = ((fromStart - _gutter) / colW).floor().clamp(0, widget.days.length - 1);
    final minutes = (local.dy / widget.hourHeight * 60).clamp(0, 24 * 60 - 15).round();
    final snapped = (minutes / 15).round() * 15;
    final d = widget.days[col];
    return DateTime(d.year, d.month, d.day).add(Duration(minutes: snapped));
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final first = DateTime(days.first.year, days.first.month, days.first.day);
    final last = DateTime(days.last.year, days.last.month, days.last.day + 1);
    final occurrences = ref.watch(occurrencesProvider((first, last))).where((o) => !o.event.allDay).toList();
    final tasks = ref
        .watch(tasksProvider)
        .where((t) => t.scheduledStart != null && !t.scheduledStart!.isBefore(first) && t.scheduledStart!.isBefore(last))
        .toList();
    final now = ref.watch(clockProvider)();
    final dt = DateText.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hh = widget.hourHeight;

    return SingleChildScrollView(
      controller: _scroll,
      child: SizedBox(
        height: 24 * hh + 8,
        child: LayoutBuilder(builder: (context, constraints) {
          final colW = (constraints.maxWidth - _gutter) / days.length;
          final children = <Widget>[];

          // Hour grid.
          for (var h = 0; h < 24; h++) {
            children.add(PositionedDirectional(
              top: h * hh,
              start: 0,
              end: 0,
              height: hh,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: _gutter,
                  child: Transform.translate(
                    offset: const Offset(0, -7),
                    child: h == 0
                        ? const SizedBox.shrink()
                        : Text(dt.hourLabel(h), textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                ),
                Expanded(child: Container(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5))),
              ]),
            ));
          }
          // Day separators + weekend tint (week view).
          if (_isWeek) {
            for (var i = 0; i < days.length; i++) {
              children.add(PositionedDirectional(
                top: 0,
                bottom: 0,
                start: _gutter + i * colW,
                width: colW,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: days[i].weekday >= 6 ? Brand.weekend.withValues(alpha: 0.04) : null,
                      border: BorderDirectional(start: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4))),
                    ),
                  ),
                ),
              ));
            }
          }

          // Events per day column, overlap-aware.
          for (var i = 0; i < days.length; i++) {
            final dayStart = DateTime(days[i].year, days[i].month, days[i].day);
            final dayEnd = dayStart.add(const Duration(days: 1));
            final dayOccs = occurrences.where((o) => o.start.isBefore(dayEnd) && o.end.isAfter(dayStart)).toList();
            final dayTasks = tasks.where((t) => t.scheduledStart!.isAfter(dayStart.subtract(const Duration(seconds: 1))) && t.scheduledStart!.isBefore(dayEnd)).toList();
            final spans = <(DateTime, DateTime)>[
              for (final o in dayOccs) (o.start.isBefore(dayStart) ? dayStart : o.start, o.end.isAfter(dayEnd) ? dayEnd : o.end),
              for (final t in dayTasks) (t.scheduledStart!, t.scheduledEnd!),
            ];
            final layout = layoutOverlaps(spans);
            for (var k = 0; k < spans.length; k++) {
              final (s, e) = spans[k];
              final (col, cols) = layout[k]!;
              final top = s.difference(dayStart).inMinutes / 60 * hh;
              final height = (e.difference(s).inMinutes / 60 * hh).clamp(22.0, double.infinity);
              final w = colW / cols;
              final child = k < dayOccs.length
                  ? _EventBlock(occurrence: dayOccs[k], compact: _isWeek, size: Size(w - 3, height))
                  : _TaskBlock(task: dayTasks[k - dayOccs.length], compact: _isWeek, size: Size(w - 3, height));
              children.add(PositionedDirectional(
                top: top,
                start: _gutter + i * colW + col * w + 1,
                width: w - 3,
                height: height - 2,
                child: child,
              ));
            }
          }

          // Current time indicator.
          for (var i = 0; i < days.length; i++) {
            if (days[i].year == now.year && days[i].month == now.month && days[i].day == now.day) {
              final top = (now.hour * 60 + now.minute) / 60 * hh;
              children.add(PositionedDirectional(
                top: top - 4,
                start: _gutter + i * colW - 4,
                width: colW + 4,
                height: 8,
                child: IgnorePointer(
                  child: Row(children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Brand.weekend, shape: BoxShape.circle)),
                    Expanded(child: Container(height: 2, color: Brand.weekend)),
                  ]),
                ),
              ));
            }
          }

          return DragTarget<TimelineDrag>(
            onWillAcceptWithDetails: (_) => true,
            onAcceptWithDetails: (details) {
              final item = details.data;
              final size = switch (item) {
                DragOccurrence() => Size(colW, 40),
                DragTask() => Size(colW, 40),
              };
              final newStart = _dropTime(details.offset, size);
              switch (item) {
                case DragOccurrence(:final occurrence):
                  if (newStart != occurrence.start) moveOccurrence(context, ref, occurrence, newStart);
                case DragTask(:final task):
                  rescheduleTask(context, ref, task, newStart);
              }
            },
            builder: (context, candidates, _) => Stack(
              key: _stackKey,
              children: [
                if (candidates.isNotEmpty)
                  Positioned.fill(child: ColoredBox(color: scheme.primary.withValues(alpha: 0.03))),
                ...children,
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _EventBlock extends ConsumerWidget {
  const _EventBlock({required this.occurrence, required this.compact, required this.size});
  final EventOccurrence occurrence;
  final bool compact;
  final Size size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = occurrence.event;
    final color = context.categoryColor(e.category);
    final dt = DateText.of(context);
    final scheme = Theme.of(context).colorScheme;
    final tall = size.height > 44;

    Widget block({double opacity = 1}) => Opacity(
          opacity: opacity,
          child: Material(
            color: Color.alphaBlend(color.withValues(alpha: 0.16), scheme.surface),
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => showEventDetails(context, occurrence),
              child: Container(
                width: size.width,
                height: size.height,
                decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: color, width: 4))),
                padding: EdgeInsetsDirectional.fromSTEB(compact ? 3 : 8, 2, 4, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      if (!compact && e.isRecurring) Icon(Icons.repeat, size: 12, color: scheme.onSurfaceVariant),
                      if (!compact && e.persistentAlarm) Icon(Icons.alarm, size: 12, color: scheme.onSurfaceVariant),
                      Expanded(
                        child: Text(
                          e.title,
                          maxLines: tall ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: compact ? 10.5 : 13, fontWeight: FontWeight.w600, height: 1.2, color: scheme.onSurface),
                        ),
                      ),
                    ]),
                    if (tall && !compact)
                      Text(dt.timeRange(occurrence.start, occurrence.end),
                          maxLines: 1, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ),
        );

    return LongPressDraggable<TimelineDrag>(
      data: DragOccurrence(occurrence),
      hapticFeedbackOnStart: true,
      onDragStarted: Haptics.drag,
      feedback: Material(elevation: 6, borderRadius: BorderRadius.circular(8), child: block()),
      childWhenDragging: block(opacity: 0.3),
      child: block(),
    );
  }
}

class _TaskBlock extends ConsumerWidget {
  const _TaskBlock({required this.task, required this.compact, required this.size});
  final TaskItem task;
  final bool compact;
  final Size size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.categoryColor(task.category);
    final scheme = Theme.of(context).colorScheme;

    Widget block({double opacity = 1}) => Opacity(
          opacity: opacity,
          child: Material(
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: color, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => openTaskEditor(context, task: task),
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 2, 4, 2),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GestureDetector(
                      onTap: () {
                        ref.read(tasksProvider.notifier).toggleDone(task);
                        Haptics.success();
                      },
                      child: Icon(task.done ? Icons.check_circle : Icons.radio_button_unchecked, size: compact ? 12 : 16, color: color),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 10.5 : 12.5,
                          height: 1.2,
                          decoration: task.done ? TextDecoration.lineThrough : null,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        );

    return LongPressDraggable<TimelineDrag>(
      data: DragTask(task),
      onDragStarted: Haptics.drag,
      feedback: Material(elevation: 6, borderRadius: BorderRadius.circular(8), child: block()),
      childWhenDragging: block(opacity: 0.3),
      child: block(),
    );
  }
}

/// All-day events as chips above the timeline.
class AllDayStrip extends ConsumerWidget {
  const AllDayStrip({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allDay = ref.watch(dayOccurrencesProvider(day)).where((o) => o.event.allDay).toList();
    if (allDay.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: [
          for (final o in allDay)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: ActionChip(
                avatar: Icon(kindIcon(o.event.kind), size: 16, color: context.categoryColor(o.event.category)),
                label: Text(o.event.title),
                onPressed: () => showEventDetails(context, o),
              ),
            ),
        ],
      ),
    );
  }
}
