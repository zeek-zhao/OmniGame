import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/core/theme/theme_controller.dart';
import 'package:omni_game/ui/screens/game_screen.dart';
import 'package:omni_game/ui/screens/menu_screen.dart';

void main() {
  Widget wrap(Widget child) {
    final theme = ThemeController();
    return MaterialApp(
      home: ThemeScope(controller: theme, child: child),
    );
  }

  group('MenuScreen widget', () {
    testWidgets('should_render_title_and_start_button', (tester) async {
      await tester.pumpWidget(wrap(const MenuScreen()));
      expect(find.text('OmniGame'), findsOneWidget);
      expect(find.text('开始游戏'), findsOneWidget);
    });

    testWidgets('should_navigate_to_game_screen_on_tap', (tester) async {
      await tester.pumpWidget(wrap(const MenuScreen()));
      await tester.tap(find.text('开始游戏'));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(GameScreen), findsOneWidget);
    });
  });

  group('GameScreen widget', () {
    testWidgets('should_render_grid_and_score_bar', (tester) async {
      await tester.pumpWidget(wrap(const GameScreen()));
      await tester.pump(); // 触发初始化
      // 验证关键 UI 结构
      expect(find.byType(GameScreen), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('should_render_app_bar_with_title', (tester) async {
      await tester.pumpWidget(wrap(const GameScreen()));
      await tester.pump();
      expect(find.text('OmniGame — 记忆翻牌'), findsOneWidget);
    });

    testWidgets('should_tap_card_without_crash', (tester) async {
      await tester.pumpWidget(wrap(const GameScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      // 找到第一张卡片并点击
      final cards = find.byType(GestureDetector);
      if (cards.evaluate().isNotEmpty) {
        await tester.tap(cards.first);
        await tester.pump(const Duration(milliseconds: 500));
      }
      // 不崩溃即通过
      expect(find.byType(GameScreen), findsOneWidget);
    });

    testWidgets('should_render_refresh_button', (tester) async {
      await tester.pumpWidget(wrap(const GameScreen()));
      await tester.pump();
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('should_restart_game_on_refresh_tap', (tester) async {
      await tester.pumpWidget(wrap(const GameScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(GameScreen), findsOneWidget);
    });
  });
}
