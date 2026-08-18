import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:omni_game/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('ThemeController', () {
    late ThemeController controller;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      controller = ThemeController(preferences: SharedPreferencesAsync());
    });

    tearDown(() => controller.dispose());

    test('should_default_to_light_theme', () {
      expect(controller.preset, AppThemePreset.light);
      expect(controller.theme.brightness, Brightness.light);
    });

    test('should_change_theme_and_notify', () async {
      var notifications = 0;
      controller.addListener(() => notifications++);
      await controller.setPreset(AppThemePreset.dark);
      expect(controller.preset, AppThemePreset.dark);
      expect(controller.theme.brightness, Brightness.dark);
      expect(notifications, 1);
    });

    test('should_persist_and_restore_theme', () async {
      await controller.setPreset(AppThemePreset.ocean);
      final restored = ThemeController(preferences: SharedPreferencesAsync());
      await restored.load();
      expect(restored.preset, AppThemePreset.ocean);
      restored.dispose();
    });

    test('should_not_notify_when_selecting_current_theme', () async {
      var notifications = 0;
      controller.addListener(() => notifications++);
      await controller.setPreset(AppThemePreset.light);
      expect(notifications, 0);
    });
  });
}
