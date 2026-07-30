import 'dart:math';

import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/game/models/card_model.dart';
import 'package:omni_game/services/game_engine_service.dart';

/// 负责生成初始随机棋盘。
///
/// 优先使用注入的 [GameEngineService]（C++ 实现）；
/// 若未注入则回退到内置的 Dart Fisher-Yates 实现。
class ShuffleEngine {
  ShuffleEngine({GameEngineService? engineService, Random? random})
      : _engineService = engineService,
        _random = random ?? Random();

  final GameEngineService? _engineService;
  final Random _random;

  /// 生成一个洗牌后的 [BoardModel]。
  BoardModel createShuffledBoard({int? seed}) {
    final List<int> patterns;

    if (_engineService != null) {
      // 使用 C++ 引擎（原生平台）
      patterns = _engineService.shufflePatterns(kTotalCards, seed: seed);
    } else {
      // 纯 Dart fallback
      patterns = _dartShuffle(seed: seed);
    }

    final cards = List.generate(kTotalCards, (i) => CardModel(id: i, pattern: patterns[i]));
    return BoardModel(cards: cards);
  }

  List<int> _dartShuffle({int? seed}) {
    final rng = seed != null ? Random(seed) : _random;
    final list = List.generate(kTotalCards, (i) => i ~/ 2);
    for (var i = list.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }
}
