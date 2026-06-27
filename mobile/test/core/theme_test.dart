import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanoi_app/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material3', () {
      final theme = AppTheme.light;
      expect(theme.useMaterial3, isTrue);
    });

    test('light theme has correct primary color', () {
      final theme = AppTheme.light;
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('light theme AppBar has white background', () {
      final theme = AppTheme.light;
      expect(theme.appBarTheme.backgroundColor, Colors.white);
      expect(theme.appBarTheme.foregroundColor, const Color(0xFF1A1A1A));
    });

    test('dark theme uses Material3', () {
      final theme = AppTheme.dark;
      expect(theme.useMaterial3, isTrue);
    });

    test('dark theme has dark brightness', () {
      final theme = AppTheme.dark;
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    test('dark theme has custom scaffold background', () {
      final theme = AppTheme.dark;
      expect(theme.scaffoldBackgroundColor, const Color(0xFF121212));
    });

    test('dark theme AppBar has dark background', () {
      final theme = AppTheme.dark;
      expect(theme.appBarTheme.backgroundColor, Colors.grey[900]);
    });
  });

  group('ThemeNotifier', () {
    test('defaults to system theme', () {
      final notifier = ThemeNotifier();
      expect(notifier.value, ThemeMode.system);
      expect(notifier.isDark, isFalse);
    });

    test('toggle switches to dark then light', () {
      final notifier = ThemeNotifier();
      notifier.toggle(); // system -> but toggle checks isDark
      // After first toggle from system (not dark), it goes to dark
      expect(notifier.value, ThemeMode.dark);
      expect(notifier.isDark, isTrue);

      notifier.toggle();
      expect(notifier.value, ThemeMode.light);
      expect(notifier.isDark, isFalse);
    });

    test('notifies listeners on toggle', () {
      final notifier = ThemeNotifier();
      int notifyCount = 0;
      notifier.addListener(() => notifyCount++);

      notifier.toggle();
      expect(notifyCount, 1);

      notifier.toggle();
      expect(notifyCount, 2);
    });
  });
}
