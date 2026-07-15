import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/helpers/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local/hive_service.dart';

// ─────────────────────────────────────────────
//  main – Hive init → ProviderScope → MaterialApp
// ─────────────────────────────────────────────
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait for consistent tracing experience
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialise Hive
  await HiveService.init();

  runApp(
    const ProviderScope(
      child: TraceNestApp(),
    ),
  );
}

class TraceNestApp extends StatelessWidget {
  const TraceNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TraceNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      routerConfig: AppRouter.router,
    );
  }
}
