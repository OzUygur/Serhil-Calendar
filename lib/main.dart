import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/providers.dart';
import 'data/store/json_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final store = await HiveJsonStore.open();
  runApp(
    ProviderScope(
      overrides: [jsonStoreProvider.overrideWithValue(store)],
      child: const KalindarApp(),
    ),
  );
}
