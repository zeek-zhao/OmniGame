import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/game/controllers/game_controller.dart';
import 'package:omni_game/game/engine/shuffle_engine.dart';
import 'package:omni_game/services/timer_service.dart';

GameController makeCtrl({int? seed}) => GameController(
      shuffle: ShuffleEngine(random: Random(seed ?? 0)),
      evaluationDelay: Duration.zero,
    );

void main() {
  group('GameController — 初始化', () {
    test('should_start_with_fresh_board_after_startNewGame', () {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      expect(ctrl.board.cards.length, 16);
      expect(ctrl.score, 0);
      expect(ctrl.isWon, isFalse);
      ctrl.dispose();
    });

    test('should_format_elapsed_as_mm_ss', () {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      expect(ctrl.elapsedFormatted, '00:00');
      ctrl.dispose();
    });
  });

  group('GameController — 翻牌', () {
    test('should_flip_first_card', () {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      ctrl.flipCard(0);
      expect(ctrl.board.cards[0].isFaceUp, isTrue);
      expect(ctrl.firstFlipped, isNotNull);
      ctrl.dispose();
    });

    test('should_ignore_already_faceUp_card', () {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      ctrl.flipCard(0);
      ctrl.flipCard(0);
      expect(ctrl.board.faceUpCards.length, 1);
      ctrl.dispose();
    });

    test('should_match_pair_and_update_score', () async {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      final cards = ctrl.board.cards;
      int? first, second;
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
      await Future<void>.delayed(Duration.zero);
      expect(ctrl.score, 10);
      expect(ctrl.board.cards[first].isMatched, isTrue);
      ctrl.dispose();
    });

    test('should_flip_both_down_on_mismatch', () async {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      final cards = ctrl.board.cards;
      int? a, b;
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

    test('should_detect_won_after_all_pairs_matched', () async {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      final matched = <int>{};
      while (!ctrl.isWon) {
        final board = ctrl.board;
        int? first, second;
        for (var i = 0; i < board.cards.length && second == null; i++) {
          if (matched.contains(board.cards[i].pattern)) continue;
          if (!board.cards[i].isFaceDown) continue;
          for (var j = i + 1; j < board.cards.length; j++) {
            if (board.cards[i].pattern == board.cards[j].pattern && board.cards[j].isFaceDown) {
              first = i;
              second = j;
              break;
            }
          }
        }
        if (first == null) break;
        ctrl.flipCard(first);
        ctrl.flipCard(second!);
        await Future<void>.delayed(Duration.zero);
        matched.add(ctrl.board.cards[first].pattern);
      }
      expect(ctrl.isWon, isTrue);
      expect(ctrl.score, greaterThan(0));
      ctrl.dispose();
    });
  });

  group('GameController — notifyListeners', () {
    test('should_notify_on_flipCard', () {
      final ctrl = makeCtrl();
      ctrl.startNewGame();
      var notified = false;
      ctrl.addListener(() => notified = true);
      ctrl.flipCard(0);
      expect(notified, isTrue);
      ctrl.dispose();
    });

    test('should_use_custom_timer_service', () {
      final timer = TimerService();
      final ctrl = GameController(
        shuffle: ShuffleEngine(random: Random(0)),
        timer: timer,
        evaluationDelay: Duration.zero,
      );
      ctrl.startNewGame();
      expect(timer.isRunning, isTrue);
      ctrl.dispose();
    });
  });

  group('GameController — 重玩', () {
    test('should_reset_state_on_startNewGame', () async {
      final ctrl = makeCtrl();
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
