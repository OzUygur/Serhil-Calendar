import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/celebration.dart';
import '../../core/widgets/common.dart';
import '../../data/models/day_journal.dart';
import '../../data/models/habit.dart';
import '../../data/repositories/providers.dart';
import '../../l10n/app_localizations.dart';
import 'daily_facts.dart';
import 'daily_word.dart';
import 'daily_verses.dart';

/// Card with a coloured header ribbon, like the sections of a paper planner.
class PlannerCard extends StatelessWidget {
  const PlannerCard({super.key, required this.title, required this.icon, required this.color, required this.child, this.trailing});
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
          decoration: BoxDecoration(color: color.withValues(alpha: dark ? 0.22 : 0.16)),
          child: Row(children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
            ?trailing,
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 12), child: child),
      ]),
    );
  }
}

// ---------------------------------------------------------------- progress ---

/// "Today's progress" bar: aqua → green gradient, like the logo's cap and check.
class DayProgressCard extends ConsumerWidget {
  const DayProgressCard({super.key, required this.day, this.onOpen});
  final DateTime day;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(dayProgressProvider(day));
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.auto_awesome, size: 18, color: Brand.aqua),
              const SizedBox(width: 8),
              Expanded(child: Text(l.todaysProgress, style: const TextStyle(fontWeight: FontWeight.w800))),
              Text('${p.percent}%', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: scheme.primary)),
              if (onOpen != null) ...[const SizedBox(width: 4), Icon(Icons.chevron_right, color: scheme.onSurfaceVariant, size: 20)],
            ]),
            const SizedBox(height: 10),
            _GradientBar(value: p.fraction),
            const SizedBox(height: 6),
            Text(
              l.progressDoneOf(p.done.floor(), p.total),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ]),
        ),
      ),
    );
  }
}

class _GradientBar extends StatelessWidget {
  const _GradientBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 12,
          child: Stack(children: [
            Positioned.fill(child: ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest)),
            TweenAnimationBuilder<double>(
              tween: Tween(end: value.clamp(0, 1)),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: v,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: Brand.progressGradient, borderRadius: BorderRadius.all(Radius.circular(10))),
                ),
              ),
            ),
          ]),
        ),
      );
}

// ------------------------------------------------------------------- verse ---

/// Verse / dua of the day: Arabic with vowel marks, meaning, source.
/// What the daily card shows.
enum DailyKind { verse, math, science, english }

/// Daily card: verse & dua, a math formula or a science fact. The tab that
/// opens rotates by day; "show another" pages through the chosen kind.
class VerseCard extends ConsumerStatefulWidget {
  const VerseCard({super.key, required this.day});
  final DateTime day;

  @override
  ConsumerState<VerseCard> createState() => _VerseCardState();
}

class _VerseCardState extends ConsumerState<VerseCard> {
  late DailyKind _kind = DailyKind.values[widget.day.difference(DateTime(widget.day.year)).inDays % DailyKind.values.length];
  final _offsets = {for (final k in DailyKind.values) k: 0};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final offset = _offsets[_kind]!;
    final (index, total) = switch (_kind) {
      DailyKind.verse => (dailyVerses.indexOf(verseFor(widget.day, offset: offset)), dailyVerses.length),
      DailyKind.math => (mathFacts.indexOf(factFor(mathFacts, widget.day, offset: offset)), mathFacts.length),
      DailyKind.science => (scienceFacts.indexOf(factFor(scienceFacts, widget.day, offset: offset)), scienceFacts.length),
      DailyKind.english => (dailyWords.indexOf(wordFor(widget.day, offset: offset)), dailyWords.length),
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: dark ? null : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE6F2FF), Colors.white]),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const BrandLogo(size: 26),
            const SizedBox(width: 8),
            Expanded(child: Text(l.dailyInsight, style: const TextStyle(fontWeight: FontWeight.w800))),
            Text('${index + 1} / $total', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final k in DailyKind.values)
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                showCheckmark: false,
                avatar: Icon(_kindIcon(k), size: 16, color: k == _kind ? scheme.onSecondaryContainer : _kindColor(k)),
                label: Text(_kindLabel(l, k)),
                selected: k == _kind,
                onSelected: (_) {
                  Haptics.tap();
                  setState(() => _kind = k);
                },
              ),
          ]),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, a) => FadeTransition(opacity: a, child: SizeTransition(sizeFactor: a, child: child)),
            child: KeyedSubtree(key: ValueKey((_kind, offset)), child: _body(context)),
          ),
          Align(
            child: TextButton.icon(
              onPressed: () {
                Haptics.tap();
                setState(() => _offsets[_kind] = offset + 1);
              },
              icon: const Icon(Icons.autorenew, size: 18),
              label: Text(l.anotherVerse),
            ),
          ),
        ]),
      ),
    );
  }

  static IconData _kindIcon(DailyKind k) => switch (k) {
        DailyKind.verse => Icons.menu_book_rounded,
        DailyKind.math => Icons.functions_rounded,
        DailyKind.science => Icons.science_outlined,
        DailyKind.english => Icons.translate_rounded,
      };

  static Color _kindColor(DailyKind k) => switch (k) {
        DailyKind.verse => Brand.aqua,
        DailyKind.math => Brand.navy,
        DailyKind.science => Brand.limeDeep,
        DailyKind.english => Brand.sky,
      };

  static String _kindLabel(AppLocalizations l, DailyKind k) => switch (k) {
        DailyKind.verse => l.insightVerse,
        DailyKind.math => l.insightMath,
        DailyKind.science => l.insightScience,
        DailyKind.english => l.insightEnglish,
      };

  Widget _body(BuildContext context) {
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? scheme.primary : Brand.navy;
    final offset = _offsets[_kind]!;
    if (_kind == DailyKind.verse) {
      final verse = verseFor(widget.day, offset: offset);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: AlignmentDirectional.centerStart, child: Pill(label: verse.titleIn(lang), color: Brand.aqua)),
        const SizedBox(height: 8),
        Text(
          // The end-of-ayah sign needs an ayah number inside it; show the
          // two verses on separate lines instead.
          verse.arabic.replaceAll(' ۝ ', '\n'),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontFamily: AppFonts.uyghur, fontSize: 22, height: 2, color: ink, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(verse.meaningIn(lang), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(verse.sourceIn(lang),
            textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
      ]);
    }
    if (_kind == DailyKind.english) return _wordBody(context, wordFor(widget.day, offset: offset));
    final fact = _kind == DailyKind.math ? factFor(mathFacts, widget.day, offset: offset) : factFor(scienceFacts, widget.day, offset: offset);
    final color = _kindColor(_kind);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(alignment: AlignmentDirectional.centerStart, child: Pill(label: fact.titleIn(lang), color: dark ? scheme.secondary : color)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: (dark ? scheme.secondary : color).withValues(alpha: dark ? 0.12 : 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: (dark ? scheme.secondary : color).withValues(alpha: 0.25)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          // Formulas always read left-to-right, also in Uyghur.
          child: Text(
            fact.formula,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(fact.meaningIn(lang), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
    ]);
  }

  Widget _wordBody(BuildContext context, DailyWord w) {
    final l = context.l10n;
    final lang = context.lang;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? scheme.primary : Brand.navy;
    final accent = dark ? scheme.secondary : Brand.aqua;
    final pos = switch (w.pos) {
      WordPos.noun => l.posNoun,
      WordPos.verb => l.posVerb,
      WordPos.adj => l.posAdj,
      WordPos.adv => l.posAdv,
    };
    final translation = w.exampleIn(lang);

    Widget chips(String label, List<String> words, Color color) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 112,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            ),
            Expanded(
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final x in words)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: dark ? 0.18 : 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(x, textDirection: TextDirection.ltr, style: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w600, color: ink)),
                  ),
              ]),
            ),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: dark ? 0.12 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Column(children: [
          Text(w.word,
              textDirection: TextDirection.ltr,
              style: TextStyle(fontFamily: 'Roboto', fontSize: 30, fontWeight: FontWeight.w800, color: ink, letterSpacing: 0.5)),
          Text(pos, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, fontStyle: FontStyle.italic)),
          const SizedBox(height: 6),
          Text(w.meaningIn(lang), textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ]),
      ),
      if (w.synonyms.isNotEmpty) chips(l.wordSynonyms, w.synonyms, Brand.limeDeep),
      if (w.antonyms.isNotEmpty) chips(l.wordAntonyms, w.antonyms, Colors.redAccent),
      const SizedBox(height: 10),
      Text(l.wordExample, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
      const SizedBox(height: 4),
      Text('“${w.example}”',
          textDirection: TextDirection.ltr,
          style: TextStyle(fontFamily: 'Roboto', fontSize: 16, fontStyle: FontStyle.italic, color: ink)),
      if (translation != null) ...[
        const SizedBox(height: 2),
        Text(translation, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
      ],
    ]);
  }
}

// -------------------------------------------------------------- priorities ---

class PrioritiesCard extends ConsumerWidget {
  const PrioritiesCard({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final journal = ref.watch(dayJournalProvider(day));
    final notifier = ref.read(journalProvider.notifier);
    // Always show at least three lines, like the paper page.
    final items = [...journal.priorities, for (var i = journal.priorities.length; i < 3; i++) const PlannerItem(text: '')];
    final active = journal.activePriorities;
    void setItems(List<PlannerItem> next) => notifier.edit(day, (j) => j.copyWith(priorities: next));

    return PlannerCard(
      title: l.topPriorities,
      icon: Icons.star_rounded,
      color: Brand.navy,
      trailing: active.isEmpty ? null : Text('${active.where((p) => p.done).length} / ${active.length}', style: const TextStyle(fontWeight: FontWeight.w700)),
      child: Column(children: [
        for (var i = 0; i < items.length; i++)
          _PriorityRow(
            key: ValueKey('${journal.id}-p$i'),
            index: i,
            item: items[i],
            removable: items.length > 3,
            onChanged: (item) {
              final next = [...items]..[i] = item;
              final becameDone = item.done && !items[i].done;
              setItems(next);
              if (becameDone) {
                final all = next.where((p) => p.text.trim().isNotEmpty);
                Celebration.burst(context, message: all.every((p) => p.done) ? l.allPrioritiesDone : null);
              }
            },
            onRemove: () => setItems([...items]..removeAt(i)),
          ),
        if (items.length < DayJournal.maxPriorities)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setItems([...items, const PlannerItem(text: '')]),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.addLine),
            ),
          ),
      ]),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({super.key, required this.index, required this.item, required this.onChanged, required this.onRemove, required this.removable});
  final int index;
  final PlannerItem item;
  final ValueChanged<PlannerItem> onChanged;
  final VoidCallback onRemove;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasText = item.text.trim().isNotEmpty;
    return Row(children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: '${index + 1}',
        onPressed: hasText ? () => onChanged(item.copyWith(done: !item.done)) : null,
        icon: Icon(
          item.done ? Icons.star_rounded : Icons.star_outline_rounded,
          color: item.done ? const Color(0xFFF2A600) : scheme.outline,
        ),
      ),
      Expanded(
        child: JournalTextField(
          value: item.text,
          hint: context.l10n.priorityHint(index + 1),
          done: item.done,
          onChanged: (t) => onChanged(item.copyWith(text: t)),
        ),
      ),
      if (removable)
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: context.l10n.removeLine,
          onPressed: onRemove,
          icon: Icon(Icons.close, size: 18, color: scheme.outline),
        ),
    ]);
  }
}

// ---------------------------------------------------------------- gratitude ---

class GratitudeCard extends ConsumerWidget {
  const GratitudeCard({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final journal = ref.watch(dayJournalProvider(day));
    final lines = [
      for (var i = 0; i < DayJournal.gratitudeLines; i++) i < journal.gratitude.length ? journal.gratitude[i] : '',
    ];
    return PlannerCard(
      title: l.gratitude,
      icon: Icons.local_florist_rounded,
      color: Brand.limeDeep,
      child: Column(children: [
        for (var i = 0; i < lines.length; i++)
          Row(children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 10),
              child: Icon(Icons.local_florist_outlined, size: 18, color: Brand.lime),
            ),
            Expanded(
              child: JournalTextField(
                key: ValueKey('${journal.id}-g$i'),
                value: lines[i],
                hint: l.gratitudeHint,
                onChanged: (t) => ref.read(journalProvider.notifier).edit(day, (j) => j.copyWith(gratitude: [...lines]..[i] = t)),
              ),
            ),
          ]),
      ]),
    );
  }
}

// ------------------------------------------------------------------- notes ---

enum JournalNoteKind { notes, learning }

class JournalNoteCard extends ConsumerWidget {
  const JournalNoteCard({super.key, required this.day, required this.kind});
  final DateTime day;
  final JournalNoteKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final journal = ref.watch(dayJournalProvider(day));
    final isNotes = kind == JournalNoteKind.notes;
    return PlannerCard(
      title: isNotes ? l.dontForget : l.learningSummary,
      icon: isNotes ? Icons.push_pin_rounded : Icons.menu_book_rounded,
      color: isNotes ? const Color(0xFFE0A100) : Brand.aqua,
      child: JournalTextField(
        key: ValueKey('${journal.id}-${kind.name}'),
        value: isNotes ? journal.notes : journal.learning,
        hint: isNotes ? l.notesHint : l.learningHint,
        lines: 3,
        onChanged: (t) => ref
            .read(journalProvider.notifier)
            .edit(day, (j) => isNotes ? j.copyWith(notes: t) : j.copyWith(learning: t)),
      ),
    );
  }
}

/// Text field that keeps its own controller (so typing is never interrupted
/// by provider rebuilds) and saves with a short debounce.
class JournalTextField extends StatefulWidget {
  const JournalTextField({super.key, required this.value, required this.hint, required this.onChanged, this.lines = 1, this.done = false});
  final String value;
  final String hint;
  final ValueChanged<String> onChanged;
  final int lines;
  final bool done;

  @override
  State<JournalTextField> createState() => _JournalTextFieldState();
}

class _JournalTextFieldState extends State<JournalTextField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  Timer? _debounce;

  @override
  void didUpdateWidget(JournalTextField old) {
    super.didUpdateWidget(old);
    // Take remote/sync changes, but never while the user is typing.
    if (!_focus.hasFocus && widget.value != _controller.text) _controller.text = widget.value;
  }

  void _changed(String t) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => widget.onChanged(t));
  }

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      widget.onChanged(_controller.text);
    }
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller,
      focusNode: _focus,
      onChanged: _changed,
      onTapOutside: (_) => _focus.unfocus(),
      minLines: widget.lines,
      maxLines: widget.lines == 1 ? 1 : 8,
      textInputAction: widget.lines == 1 ? TextInputAction.done : TextInputAction.newline,
      style: widget.done ? TextStyle(decoration: TextDecoration.lineThrough, color: scheme.onSurfaceVariant) : null,
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        // Dashed-line look of the paper planner, as a thin underline.
        border: UnderlineInputBorder(borderSide: BorderSide(color: Brand.sky.withValues(alpha: 0.7))),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Brand.sky.withValues(alpha: 0.7))),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Brand.aqua, width: 2)),
      ),
    );
  }
}

// ------------------------------------------------------------------- water ---

/// Water bottle that fills glass by glass. Backed by the "water" habit, so
/// it also counts towards habit streaks and Insights.
class WaterBottleCard extends ConsumerWidget {
  const WaterBottleCard({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final habit = ref.watch(habitsProvider).where((h) => h.icon == HabitIcon.water).firstOrNull;
    final target = habit?.target ?? 8;
    final count = habit?.countOn(day) ?? 0;
    final bottleKey = GlobalKey();

    void change(int delta) {
      final notifier = ref.read(habitsProvider.notifier);
      final h = habit ?? Habit(id: newId(), name: l.water, icon: HabitIcon.water, target: 8);
      final next = h.checkIn(day, delta: delta);
      notifier.upsert(next);
      Haptics.tap();
      if (delta > 0 && next.doneOn(day) && !h.doneOn(day)) {
        Celebration.burst(context, origin: bottleKey, message: l.waterGoalReached);
      }
    }

    return PlannerCard(
      title: habit?.name ?? l.water,
      icon: Icons.water_drop_rounded,
      color: Brand.aqua,
      trailing: habit == null ? null : Pill(label: l.streakDays(habit.streak(day)), color: Brand.aqua, icon: Icons.local_fire_department),
      child: Row(children: [
        Semantics(
          button: true,
          label: l.glasses(count, target),
          child: GestureDetector(
            key: bottleKey,
            onTap: () => change(1),
            onLongPress: () => change(-1),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: count / target),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutBack,
              builder: (context, v, _) => CustomPaint(size: const Size(64, 100), painter: _BottlePainter(v.clamp(0, 1))),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.glasses(count, target), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(spacing: 4, runSpacing: 4, children: [
              for (var i = 0; i < target; i++)
                Icon(Icons.local_drink_rounded, size: 20, color: i < count ? Brand.aqua : Theme.of(context).colorScheme.outlineVariant),
            ]),
            const SizedBox(height: 6),
            Text(l.waterHint, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }
}

class _BottlePainter extends CustomPainter {
  _BottlePainter(this.level);
  final double level;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final body = RRect.fromLTRBR(w * 0.12, h * 0.22, w * 0.88, h, const Radius.circular(14));
    final cap = RRect.fromLTRBR(w * 0.32, 0, w * 0.68, h * 0.12, const Radius.circular(4));
    final neck = RRect.fromLTRBR(w * 0.26, h * 0.12, w * 0.74, h * 0.2, const Radius.circular(3));
    canvas.drawRRect(cap, Paint()..color = Brand.navy);
    canvas.drawRRect(neck, Paint()..color = Brand.sky);
    canvas.drawRRect(body, Paint()..color = Brand.sky.withValues(alpha: 0.25));
    canvas.save();
    canvas.clipRRect(body);
    final top = body.bottom - body.height * level;
    canvas.drawRect(
      Rect.fromLTRB(body.left, top, body.right, body.bottom),
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Brand.sky, Brand.aqua]).createShader(body.outerRect),
    );
    canvas.restore();
    canvas.drawRRect(body, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Brand.aqua);
    // gloss
    canvas.drawLine(Offset(w * 0.25, h * 0.32), Offset(w * 0.25, h * 0.82), Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.7));
    // check mark (logo) on the label
    final check = Path()
      ..moveTo(w * 0.36, h * 0.6)
      ..lineTo(w * 0.47, h * 0.7)
      ..lineTo(w * 0.68, h * 0.5);
    canvas.drawPath(check, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Brand.lime);
  }

  @override
  bool shouldRepaint(_BottlePainter old) => old.level != level;
}
