import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// OmniGame 主题预设。
enum AppThemePreset {
  light,
  dark,
  ocean,
}

extension AppThemePresetDetails on AppThemePreset {
  String get label => switch (this) {
        AppThemePreset.light => '明亮',
        AppThemePreset.dark => '深色',
        AppThemePreset.ocean => '海洋',
      };

  IconData get icon => switch (this) {
        AppThemePreset.light => Icons.light_mode,
        AppThemePreset.dark => Icons.dark_mode,
        AppThemePreset.ocean => Icons.water,
      };

  Brightness get brightness => this == AppThemePreset.dark ? Brightness.dark : Brightness.light;

  Color get seedColor => switch (this) {
        AppThemePreset.light => const Color(0xFF6750A4),
        AppThemePreset.dark => const Color(0xFFB69DF8),
        AppThemePreset.ocean => const Color(0xFF006A71),
      };
}

/// 主题状态和本地持久化控制器。
class ThemeController extends ChangeNotifier {
  ThemeController({SharedPreferencesAsync? preferences}) : _preferences = preferences;

  static const _key = 'omnigame.theme.preset';
  final SharedPreferencesAsync? _preferences;
  AppThemePreset _preset = AppThemePreset.light;

  AppThemePreset get preset => _preset;

  ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _preset.seedColor, brightness: _preset.brightness),
        useMaterial3: true,
      );

  /// 从本地存储恢复主题；没有记录时使用明亮主题。
  Future<void> load() async {
    String? value;
    try {
      value = await (_preferences ?? SharedPreferencesAsync()).getString(_key);
    } on StateError {
      // 页面在纯 widget 测试或平台尚未注册时保持默认主题。
      return;
    }
    final index = int.tryParse(value ?? '');
    if (index == null || index < 0 || index >= AppThemePreset.values.length) return;
    _preset = AppThemePreset.values[index];
    notifyListeners();
  }

  /// 切换主题并持久化。
  Future<void> setPreset(AppThemePreset next) async {
    if (_preset == next) return;
    _preset = next;
    notifyListeners();
    await (_preferences ?? SharedPreferencesAsync()).setString(_key, next.index.toString());
  }
}

/// 向页面提供主题控制器。
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({super.key, required ThemeController controller, required super.child})
      : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope is missing above this context');
    return scope!.notifier!;
  }
}
