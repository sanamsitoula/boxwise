import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/storage/hive_setup.dart';
import 'providers/app_state.dart';

/// Entry point. Initializes offline-first Hive storage before first paint,
/// then provides the single [AppState] to the widget tree.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = HiveStore();
  await store.init();

  runApp(
    ChangeNotifierProvider<AppState>(
      create: (_) => AppState(store),
      child: const BoxWiseApp(),
    ),
  );
}
