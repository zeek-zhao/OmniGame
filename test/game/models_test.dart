import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/game/models/card_model.dart';
import 'package:omni_game/game/models/board_model.dart';

void main() {
  group('CardModel', () {
    const card = CardModel(id: 0, pattern: 3);

    test('should_default_to_faceDown', () {
      expect(card.isFaceDown, isTrue);
      expect(card.isFaceUp, isFalse);
      expect(card.isMatched, isFalse);
    });

    test('should_flip_up_immutably', () {
      final flipped = card.flipUp();
      expect(flipped.isFaceUp, isTrue);
      expect(card.isFaceDown, isTrue, reason: '原始对象不应被修改');
    });

    test('should_mark_matched_immutably', () {
      final matched = card.markMatched();
      expect(matched.isMatched, isTrue);
      expect(card.isFaceDown, isTrue);
    });

    test('should_flip_down_from_faceUp', () {
      final down = card.flipUp().flipDown();
      expect(down.isFaceDown, isTrue);
    });

    test('should_support_equality', () {
      const same = CardModel(id: 0, pattern: 3);
      expect(card, equals(same));
      expect(card, isNot(equals(card.flipUp())));
    });
  });

  group('BoardModel', () {
    List<CardModel> makeCards() => List.generate(kTotalCards, (i) => CardModel(id: i, pattern: i ~/ 2));

    test('should_have_correct_initial_counts', () {
      final board = BoardModel(cards: makeCards());
      expect(board.matchedCount, 0);
      expect(board.matchedPairs, 0);
      expect(board.isComplete, isFalse);
    });

    test('should_report_complete_when_all_matched', () {
      final cards = List.generate(
        kTotalCards,
        (i) => CardModel(id: i, pattern: i ~/ 2, state: CardState.matched),
      );
      final board = BoardModel(cards: cards);
      expect(board.isComplete, isTrue);
      expect(board.matchedPairs, kTotalPairs);
    });

    test('should_replace_card_immutably', () {
      final board = BoardModel(cards: makeCards());
      final updated = board.replaceCard(board.cards[0].flipUp());
      expect(updated.cards[0].isFaceUp, isTrue);
      expect(board.cards[0].isFaceDown, isTrue, reason: '原始棋盘不应被修改');
    });

    test('should_flip_all_faceUp_down', () {
      var board = BoardModel(cards: makeCards());
      board = board.replaceCard(board.cards[2].flipUp());
      board = board.replaceCard(board.cards[5].flipUp());
      final reset = board.flipAllFaceUpDown();
      expect(reset.faceUpCards, isEmpty);
      expect(reset.cards[0].isFaceDown, isTrue);
    });

    test('should_track_faceUp_cards', () {
      var board = BoardModel(cards: makeCards());
      board = board.replaceCard(board.cards[1].flipUp());
      expect(board.faceUpCards.length, 1);
      expect(board.faceUpCards.first.id, 1);
    });

    test('should_count_matched_pairs', () {
      var board = BoardModel(cards: makeCards());
      board = board.replaceCard(board.cards[0].markMatched());
      board = board.replaceCard(board.cards[1].markMatched());
      expect(board.matchedCount, 2);
      expect(board.matchedPairs, 1);
    });

    test('should_not_change_matched_on_flipAllFaceUpDown', () {
      var board = BoardModel(cards: makeCards());
      board = board.replaceCard(board.cards[0].markMatched());
      board = board.replaceCard(board.cards[2].flipUp());
      final reset = board.flipAllFaceUpDown();
      expect(reset.cards[0].isMatched, isTrue);
      expect(reset.cards[2].isFaceDown, isTrue);
    });
  });
}
