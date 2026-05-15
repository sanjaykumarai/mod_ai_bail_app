import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'models/prediction_record.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(PredictionRecordAdapter());
  await Hive.openBox<PredictionRecord>('predictions');
  await Hive.openBox('settings');
  await Hive.openBox('auth');

  runApp(const ProviderScope(child: NyayaAIApp()));
}

class NyayaAIApp extends ConsumerWidget {
  const NyayaAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router    = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NyayaAI — Bail Prediction System',
      debugShowCheckedModeBanner: false,
      theme:      AppTheme.light(),
      darkTheme:  AppTheme.dark(),
      themeMode:  themeMode,
      routerConfig: router,
    );
  }
}
