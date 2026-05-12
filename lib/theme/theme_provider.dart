import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.system;
  }

  void toggleTheme() {
    if (state == ThemeMode.light) {
      state = ThemeMode.dark;
    } else if (state == ThemeMode.dark) {
      state = ThemeMode.system;
    } else {
      // If system, look at brightness to decide next
      state = ThemeMode.light;
    }
  }

  void setDarkMode() => state = ThemeMode.dark;
  void setLightMode() => state = ThemeMode.light;
  void setSystemMode() => state = ThemeMode.system;
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() => ThemeNotifier());
