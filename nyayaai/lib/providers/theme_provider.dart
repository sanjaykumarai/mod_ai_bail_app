import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../core/constants/app_constants.dart';

// ------------------------------------------------------------------
// Theme Mode Provider (persisted in Hive)
// ------------------------------------------------------------------
import 'package:flutter/material.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark) {
    _load();
  }

  void _load() {
    final box   = Hive.box(AppConstants.settingsBox);
    final saved = box.get('theme_mode', defaultValue: 'dark');
    state = saved == 'light' ? ThemeMode.light : ThemeMode.dark;
  }

  void toggle() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    Hive.box(AppConstants.settingsBox)
        .put('theme_mode', next == ThemeMode.dark ? 'dark' : 'light');
  }
}
