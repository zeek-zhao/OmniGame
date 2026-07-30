import 'dart:math';

import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/game/models/card_model.dart';

/// 负责生成初始随机棋盘，使用 Fisher-Yates 洗牌算法。
class ShuffleEngine {
  ShuffleEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// 生成一个洗牌后的 [BoardModel]。
  ///
  /// 确保 [kTotalPairs] 对卡片均匀分布在棋盘中。
  BoardModel createShuffledBoard() {
    // 生成 pattern 列表：每个 pattern 出现两次
    final patterns = List.generate(kTotalCards, (i) => i ~/ 2);

    // Fisher-Yates 原地洗牌
    for (var i = patterns.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = patterns[i];
      patterns[i] = patterns[j];
      patterns[j] = tmp;
    }

    final cards = List.generate(kTotalCards, (i) => CardModel(id: i, pattern: patterns[i]));
    return BoardModel(cards: cards);
  }
}
