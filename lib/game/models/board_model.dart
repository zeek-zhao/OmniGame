import 'package:omni_game/game/models/card_model.dart';

/// 棋盘尺寸常量（4×4，共 16 张卡片，8 对）。
const int kBoardSize = 4;
const int kTotalCards = kBoardSize * kBoardSize; // 16
const int kTotalPairs = kTotalCards ~/ 2; // 8

/// 游戏棋盘，不可变值对象。
///
/// 包含 [kTotalCards] 张卡片，按位置索引排列。
class BoardModel {
  const BoardModel({required this.cards}) : assert(cards.length == kTotalCards);

  final List<CardModel> cards;

  /// 当前正面朝上（但尚未配对）的卡片列表。
  List<CardModel> get faceUpCards => cards.where((c) => c.isFaceUp).toList();

  /// 已配对成功的卡片数量。
  int get matchedCount => cards.where((c) => c.isMatched).length;

  /// 已配对的对数。
  int get matchedPairs => matchedCount ~/ 2;

  /// 是否全部配对完成（游戏胜利）。
  bool get isComplete => matchedPairs == kTotalPairs;

  /// 返回指定位置替换了卡片的新棋盘。
  BoardModel replaceCard(CardModel updated) {
    final next = List<CardModel>.from(cards);
    next[updated.id] = updated;
    return BoardModel(cards: next);
  }

  /// 将所有正面朝上（未配对）的卡片翻回背面。
  BoardModel flipAllFaceUpDown() {
    final next = cards.map((c) => c.isFaceUp ? c.flipDown() : c).toList();
    return BoardModel(cards: next);
  }

  @override
  String toString() => 'BoardModel(matched: $matchedPairs/$kTotalPairs)';
}
