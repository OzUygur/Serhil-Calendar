import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/labels.dart';
import '../../data/repositories/providers.dart';
import '../../services/backup_service.dart';

Future<void> exportBackup(WidgetRef ref) async {
  final now = ref.read(clockProvider)();
  final json = BackupService(ref.read(jsonStoreProvider)).export(now: now);
  final name = 'kalindar-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(Uint8List.fromList(utf8.encode(json)), mimeType: 'application/json', name: name)],
    fileNameOverrides: [name],
  ));
}

Future<void> importBackup(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['json']);
  if (picked == null) return;
  final bytes = await picked.readAsBytes();
  try {
    final n = await BackupService(ref.read(jsonStoreProvider)).import(utf8.decode(bytes));
    for (final p in [eventsProvider, tasksProvider, goalsProvider, habitsProvider, calendarsProvider, journalProvider]) {
      (ref.read(p.notifier) as CollectionNotifier).reload();
    }
    messenger.showSnackBar(SnackBar(content: Text(l.backupImported(n))));
  } on FormatException {
    messenger.showSnackBar(SnackBar(content: Text(l.backupInvalid)));
  }
}
