import 'package:flutter/foundation.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/labels.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../data/repositories/providers.dart';
import '../../services/ics_exporter.dart';
import '../../services/integrations_service.dart';

/// Device calendars (two-way), contacts' birthdays, email and .ics export.
class IntegrationsScreen extends ConsumerStatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  ConsumerState<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends ConsumerState<IntegrationsScreen> {
  bool _busy = false;

  Future<void> _run(Future<String> Function() job) async {
    setState(() => _busy = true);
    try {
      final msg = await job();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Haptics.success();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${context.l10n.permissionDenied} ($e)')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = DateText.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.integrations),
        bottom: _busy ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator()) : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!kIsWeb) ...[
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_iphone),
                    title: Text(l.deviceCalendar, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(l.deviceCalendarDesc),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.download),
                            label: Text(l.importEvents),
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                    final now = DateTime.now();
                                    final known = ref
                                        .read(eventsProvider)
                                        .map((e) => e.externalId)
                                        .whereType<String>()
                                        .toSet();
                                    final imported = await ref
                                        .read(deviceCalendarProvider)
                                        .importEvents(
                                          now.subtract(const Duration(days: 30)),
                                          now.add(const Duration(days: 180)),
                                          known,
                                        );
                                    ref.read(eventsProvider.notifier).upsertAll(imported);
                                    return l.importedCount(imported.length);
                                  }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            icon: const Icon(Icons.upload),
                            label: Text(l.exportEvents),
                            onPressed: _busy
                                ? null
                                : () => _run(() async {
                                    final events = ref.read(eventsProvider);
                                    final ids = await ref.read(deviceCalendarProvider).exportEvents(events);
                                    ref.read(eventsProvider.notifier).upsertAll([
                                      for (final e in events)
                                        if (ids[e.id] != null && ids[e.id] != e.externalId)
                                          e.copyWith(externalId: ids[e.id]),
                                    ]);
                                    return l.exportedCount(ids.length);
                                  }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Column(
              children: [
                if (!kIsWeb) ...[
                  ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: Text(l.importBirthdays),
                    onTap: _busy
                        ? null
                        : () => _run(() async {
                            final list = await ContactsBirthdayImporter().importBirthdays(
                              year: DateTime.now().year,
                              titleFor: l.birthdayOf,
                            );
                            ref.read(eventsProvider.notifier).upsertAll(list);
                            return l.importedCount(list.length);
                          }),
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l.emailAgenda),
                  onTap: () {
                    final now = DateTime.now();
                    final today = ref.read(dayOccurrencesProvider(now));
                    final body = today
                        .map((o) => '• ${o.event.allDay ? l.allDay : dt.timeRange(o.start, o.end)}  ${o.event.title}')
                        .join('\n');
                    EmailComposer().compose(
                      subject: '${l.todayAgenda} · ${dt.fullDate(now)}',
                      body: body.isEmpty ? l.noEvents : body,
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.ios_share),
                  title: Text(l.shareIcs),
                  onTap: () {
                    final ics = const IcsExporter().export(ref.read(eventsProvider));
                    SharePlus.instance.share(
                      ShareParams(
                        files: [
                          XFile.fromData(
                            Uint8List.fromList(utf8.encode(ics)),
                            mimeType: 'text/calendar',
                            name: 'kalindar.ics',
                          ),
                        ],
                        fileNameOverrides: const ['kalindar.ics'],
                        subject: l.appTitle,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
