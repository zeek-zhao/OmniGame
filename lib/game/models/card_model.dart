/// 游戏卡片状态。
enum CardState {
  /// 背面朝上（初始状态）。
  faceDown,

  /// 正面朝上（已翻开，等待配对判断）。
  faceUp,

  /// 已配对成功，保持翻开。
  matched,
}

/// 游戏卡片，不可变值对象。
///
/// [id] 是卡片在棋盘中的唯一位置索引（0-15）。
/// [pattern] 是配对 ID（0-7），相同 pattern 的两张卡片为一对。
class CardModel {
  const CardModel({
    required this.id,
    required this.pattern,
    this.state = CardState.faceDown,
  });

  final int id;
  final int pattern;
  final CardState state;

  /// 返回翻开状态的副本。
  CardModel flipUp() => CardModel(id: id, pattern: pattern, state: CardState.faceUp);

  /// 返回配对成功状态的副本。
  CardModel markMatched() => CardModel(id: id, pattern: pattern, state: CardState.matched);

  /// 返回翻回背面的副本。
  CardModel flipDown() => CardModel(id: id, pattern: pattern, state: CardState.faceDown);

  bool get isFaceDown => state == CardState.faceDown;
  bool get isFaceUp => state == CardState.faceUp;
  bool get isMatched => state == CardState.matched;

  @override
  bool operator ==(Object other) =>
      other is CardModel && other.id == id && other.pattern == pattern && other.state == state;

  @override
  int get hashCode => Object.hash(id, pattern, state);

  @override
  String toString() => 'CardModel(id: $id, pattern: $pattern, state: $state)';
}
