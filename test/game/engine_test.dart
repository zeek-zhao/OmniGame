import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/game/engine/match_engine.dart';
import 'package:omni_game/game/engine/shuffle_engine.dart';
import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/game/models/card_model.dart';

void main() {
  group('ShuffleEngine', () {
    test('should_produce_board_with_correct_card_count', () {
      final engine = ShuffleEngine();
      final board = engine.createShuffledBoard();
      expect(board.cards.length, kTotalCards);
    });

    test('should_contain_exactly_two_of_each_pattern', () {
      final engine = ShuffleEngine();
      final board = engine.createShuffledBoard();
      final counts = <int, int>{};
      for (final c in board.cards) {
        counts[c.pattern] = (counts[c.pattern] ?? 0) + 1;
      }
      for (final entry in counts.entries) {
        expect(entry.value, 2, reason: 'pattern ${entry.key} 应出现 2 次');
      }
      expect(counts.length, kTotalPairs);
    });

    test('should_produce_different_layouts_across_runs', () {
      final engine = ShuffleEngine();
      final boards = List.generate(10, (_) => engine.createShuffledBoard());
      final layouts = boards.map((b) => b.cards.map((c) => c.pattern).join()).toSet();
      // 10 次洗牌中至少有 2 种不同布局（概率极高）
      expect(layouts.length, greaterThan(1));
    });

    test('should_produce_deterministic_result_with_seeded_random', () {
      final engine1 = ShuffleEngine(random: Random(42));
      final engine2 = ShuffleEngine(random: Random(42));
      final b1 = engine1.createShuffledBoard();
      final b2 = engine2.createShuffledBoard();
      final p1 = b1.cards.map((c) => c.pattern).toList();
      final p2 = b2.cards.map((c) => c.pattern).toList();
      expect(p1, equals(p2));
    });
  });

  group('MatchEngine', () {
    const engine = MatchEngine();

    BoardModel makeBoard() => ShuffleEngine(random: Random(0)).createShuffledBoard();

    /// 找到两张具有相同 pattern 的卡片
    (CardModel, CardModel) findPair(BoardModel board) {
      for (var i = 0; i < board.cards.length; i++) {
        for (var j = i + 1; j < board.cards.length; j++) {
          if (board.cards[i].pattern == board.cards[j].pattern) {
            return (board.cards[i].flipUp(), board.cards[j].flipUp());
          }
        }
      }
      throw StateError('no pair found');
    }

    /// 找到两张 pattern 不同的卡片
    (CardModel, CardModel) findMismatch(BoardModel board) {
      for (var i = 0; i < board.cards.length; i++) {
        for (var j = i + 1; j < board.cards.length; j++) {
          if (board.cards[i].pattern != board.cards[j].pattern) {
            return (board.cards[i].flipUp(), board.cards[j].flipUp());
          }
        }
      }
      throw StateError('no mismatch found');
    }

    test('should_return_matched_when_patterns_equal', () {
      final board = makeBoard();
      final (a, b) = findPair(board);
      final (result, _) = engine.evaluate(board, a, b);
      expect(result, MatchResult.matched);
    });

    test('should_mark_both_cards_matched_on_success', () {
      final board = makeBoard();
      final (a, b) = findPair(board);
      final (_, next) = engine.evaluate(board, a, b);
      expect(next.cards[a.id].isMatched, isTrue);
      expect(next.cards[b.id].isMatched, isTrue);
    });

    test('should_return_notMatched_when_patterns_differ', () {
      final board = makeBoard();
      final (a, b) = findMismatch(board);
      final (result, _) = engine.evaluate(board, a, b);
      expect(result, MatchResult.notMatched);
    });

    test('should_flip_both_cards_down_on_mismatch', () {
      final board = makeBoard();
      final (a, b) = findMismatch(board);
      final (_, next) = engine.evaluate(board, a, b);
      expect(next.cards[a.id].isFaceDown, isTrue);
      expect(next.cards[b.id].isFaceDown, isTrue);
    });

    test('should_return_sameCard_when_ids_equal', () {
      final board = makeBoard();
      final card = board.cards[0].flipUp();
      final (result, _) = engine.evaluate(board, card, card);
      expect(result, MatchResult.sameCard);
    });

    test('should_detect_board_complete_after_all_pairs_matched', () {
      // 手动配对所有卡片
      var board = makeBoard();
      const matchEngine = MatchEngine();
      final matched = <int>{};
      for (final card in board.cards) {
        if (matched.contains(card.pattern)) continue;
        final pair = board.cards.where((c) => c.pattern == card.pattern).toList();
        final (_, next) = matchEngine.evaluate(board, pair[0].flipUp(), pair[1].flipUp());
        board = next;
        matched.add(card.pattern);
      }
      expect(board.isComplete, isTrue);
    });
  });
}
