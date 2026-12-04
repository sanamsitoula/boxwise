import 'package:flutter/material.dart';

import 'core/routes.dart';
import 'core/theme.dart';

/// Root widget. Material 3 with the BoxWise brand theme; go_router drives nav.
class BoxWiseApp extends StatelessWidget {
  const BoxWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BoxWise',
      debugShowCheckedModeBanner: false,
      theme: BoxWiseTheme.light(),
      darkTheme: BoxWiseTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
