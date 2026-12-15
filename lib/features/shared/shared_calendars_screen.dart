import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/shared_calendar.dart';
import '../../data/repositories/providers.dart';
import '../account/account_screen.dart';

/// Family / classroom / department calendars with role-based permissions
/// and sync.
class SharedCalendarsScreen extends ConsumerWidget {
  const SharedCalendarsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final calendars = ref.watch(calendarsProvider);
    final sync = ref.watch(syncProvider);
    final events = ref.watch(eventsProvider);
    final account = ref.watch(accountProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.sharedCalendars)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.newSharedCalendar),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Card(
            child: account == null
                ? ListTile(
                    leading: const Icon(Icons.cloud_off_outlined),
                    title: Text(l.signInToShare),
                    trailing: FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen())),
                      child: Text(l.signIn),
                    ),
                  )
                : ListTile(
                    leading: sync.syncing
                        ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(sync.problem == SyncProblem.offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined),
                    title: Text(sync.problem == SyncProblem.offline
                        ? l.syncOffline
                        : sync.lastSynced == null
                            ? l.neverSynced
                            : l.lastSynced(dt.time(sync.lastSynced!))),
                    subtitle: Text(account.email, textDirection: TextDirection.ltr),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen())),
                    trailing: FilledButton.tonal(
                      onPressed: sync.syncing
                          ? null
                          : () async {
                              final n = await ref.read(syncProvider.notifier).syncNow();
                              if (context.mounted && n == 0 && ref.read(syncProvider).problem == SyncProblem.none) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.syncUpToDate)));
                              }
                            },
                      child: Text(l.syncNow),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          for (final c in calendars)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ExpansionTile(
                  shape: const Border(),
                  leading: CircleAvatar(
                    backgroundColor: CategoryColors.byIndex(c.colorIndex, Theme.of(context).brightness),
                    child: Icon(_kindIcon(c.kind), color: Colors.white, size: 20),
                  ),
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${l.sharedKindLabel(c.kind)} · ${l.calendarRoleLabel(c.myRole)} · '
                      '${events.where((e) => e.calendarId == c.id).length} ${l.navCalendar.toLowerCase()}'),
                  children: [
                    for (final m in c.members)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(radius: 14, child: Text(m.name.characters.first)),
                        title: Text(m.name),
                        trailing: c.canManageMembers
                            ? DropdownButton<CalendarRole>(
                                value: m.role,
                                underline: const SizedBox.shrink(),
                                items: [
                                  for (final r in [CalendarRole.editor, CalendarRole.viewer])
                                    DropdownMenuItem(value: r, child: Text(l.calendarRoleLabel(r))),
                                ],
                                onChanged: (r) {
                                  if (r == null) return;
                                  ref.read(calendarsProvider.notifier).upsert(c.copyWith(members: [
                                    for (final x in c.members) x == m ? CalendarMember(name: x.name, role: r, contact: x.contact) : x,
                                  ]));
                                },
                              )
                            : Text(l.calendarRoleLabel(m.role)),
                      ),
                    if (c.canManageMembers)
                      ListTile(
                        leading: const Icon(Icons.person_add_alt),
                        title: Text(l.invite),
                        onTap: () => _invite(context, ref, c),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static IconData _kindIcon(SharedCalendarKind k) => switch (k) {
        SharedCalendarKind.family => Icons.family_restroom,
        SharedCalendarKind.classroom => Icons.school_outlined,
        SharedCalendarKind.department => Icons.apartment_outlined,
      };

  Future<void> _invite(BuildContext context, WidgetRef ref, SharedCalendar c) async {
    final l = context.l10n;
    final controller = TextEditingController();
    var role = CalendarRole.viewer;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setState) => AlertDialog(
          title: Text(l.invite),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.email, hintText: l.inviteHint, helperText: l.inviteByEmailHint, helperMaxLines: 3),
            ),
            const SizedBox(height: 12),
            SegmentedButton<CalendarRole>(
              segments: [
                ButtonSegment(value: CalendarRole.editor, label: Text(l.roleEditor)),
                ButtonSegment(value: CalendarRole.viewer, label: Text(l.roleViewer)),
              ],
              selected: {role},
              onSelectionChanged: (s) => setState(() => role = s.first),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.invite)),
          ],
        ),
      ),
    );
    if (ok != true || controller.text.trim().isEmpty) return;
    final value = controller.text.trim();
    ref.read(calendarsProvider.notifier).upsert(c.copyWith(members: [
      ...c.members,
      CalendarMember(name: value.split('@').first, role: role, contact: value.contains('@') ? value : null),
    ]));
    Haptics.success();
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final name = TextEditingController();
    var kind = SharedCalendarKind.family;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setState) => AlertDialog(
          title: Text(l.newSharedCalendar),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, autofocus: true, decoration: InputDecoration(hintText: l.title)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final k in SharedCalendarKind.values)
                ChoiceChip(label: Text(l.sharedKindLabel(k)), selected: kind == k, onSelected: (_) => setState(() => kind = k)),
            ]),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    ref.read(calendarsProvider.notifier).upsert(SharedCalendar(
          id: newId(),
          name: name.text.trim(),
          kind: kind,
          colorIndex: ref.read(calendarsProvider).length % 6,
        ));
  }
}
