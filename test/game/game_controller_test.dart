import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/game/controllers/game_controller.dart';
import 'package:omni_game/game/engine/shuffle_engine.dart';

void main() {
  // 使用 0 延迟避免测试中等待动画
  GameController makeController() => GameController(
        shuffle: ShuffleEngine(random: Random(0)),
        evaluationDelay: Duration.zero,
      );

  group('GameController — 初始化', () {
    test('should_start_with_fresh_board_after_startNewGame', () {
      final ctrl = makeController();
      ctrl.startNewGame();
      expect(ctrl.board.cards.length, 16);
      expect(ctrl.score, 0);
      expect(ctrl.isWon, isFalse);
      ctrl.dispose();
    });
  });

  group('GameController — 翻牌', () {
    test('should_flip_first_card', () {
      final ctrl = makeController();
      ctrl.startNewGame();
      ctrl.flipCard(0);
      expect(ctrl.board.cards[0].isFaceUp, isTrue);
      expect(ctrl.firstFlipped, isNotNull);
      ctrl.dispose();
    });

    test('should_ignore_already_faceUp_card', () {
      final ctrl = makeController();
      ctrl.startNewGame();
      ctrl.flipCard(0);
      ctrl.flipCard(0); // 再翻同一张
      expect(ctrl.board.faceUpCards.length, 1);
      ctrl.dispose();
    });

    test('should_match_pair_and_update_score', () async {
      final ctrl = makeController();
      ctrl.startNewGame();
      // 找一对 pattern 相同的卡片
      final cards = ctrl.board.cards;
      int? first;
      int? second;
      for (var i = 0; i < cards.length && second == null; i++) {
        for (var j = i + 1; j < cards.length; j++) {
          if (cards[i].pattern == cards[j].pattern) {
            first = i;
            second = j;
            break;
          }
        }
      }
      ctrl.flipCard(first!);
      ctrl.flipCard(second!);
      // 等待 evaluationDelay（设为 zero）
      await Future<void>.delayed(Duration.zero);
      expect(ctrl.score, 10);
      expect(ctrl.board.cards[first].isMatched, isTrue);
      expect(ctrl.board.cards[second].isMatched, isTrue);
      ctrl.dispose();
    });

    test('should_flip_both_down_on_mismatch', () async {
      final ctrl = makeController();
      ctrl.startNewGame();
      // 找两张 pattern 不同的卡片
      final cards = ctrl.board.cards;
      int? a;
      int? b;
      for (var i = 0; i < cards.length && b == null; i++) {
        for (var j = i + 1; j < cards.length; j++) {
          if (cards[i].pattern != cards[j].pattern) {
            a = i;
            b = j;
            break;
          }
        }
      }
      ctrl.flipCard(a!);
      ctrl.flipCard(b!);
      await Future<void>.delayed(Duration.zero);
      expect(ctrl.board.cards[a].isFaceDown, isTrue);
      expect(ctrl.board.cards[b].isFaceDown, isTrue);
      ctrl.dispose();
    });
  });

  group('GameController — 重玩', () {
    test('should_reset_state_on_startNewGame', () async {
      final ctrl = makeController();
      ctrl.startNewGame();
      ctrl.flipCard(0);
      ctrl.flipCard(1);
      await Future<void>.delayed(Duration.zero);
      ctrl.startNewGame();
      expect(ctrl.score, 0);
      expect(ctrl.isWon, isFalse);
      expect(ctrl.board.faceUpCards, isEmpty);
      ctrl.dispose();
    });
  });
}
