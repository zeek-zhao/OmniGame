import 'package:flutter/material.dart';
import 'package:omni_game/core/theme/theme_controller.dart';
import 'package:omni_game/ui/screens/game_screen.dart';
import 'package:omni_game/ui/screens/snake_screen.dart';

/// 主菜单页面。
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeScope.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🎮',
                style: TextStyle(fontSize: 80),
              ),
              const SizedBox(height: 16),
              const Text(
                'OmniGame',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '记忆翻牌',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 64),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(200, 56),
                  textStyle: const TextStyle(fontSize: 20),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const GameScreen()),
                  );
                },
                child: const Text('开始游戏'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 56),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SnakeScreen()),
                  );
                },
                child: const Text('贪吃蛇'),
              ),
              const SizedBox(height: 24),
              DropdownButton<AppThemePreset>(
                value: themeController.preset,
                dropdownColor: colorScheme.surface,
                iconEnabledColor: colorScheme.onPrimary,
                style: TextStyle(color: colorScheme.onSurface),
                onChanged: (preset) {
                  if (preset != null) themeController.setPreset(preset);
                },
                items: AppThemePreset.values
                    .map(
                      (preset) => DropdownMenuItem(
                        value: preset,
                        child: Row(
                          children: [
                            Icon(preset.icon, size: 18),
                            const SizedBox(width: 8),
                            Text('主题：${preset.label}'),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
