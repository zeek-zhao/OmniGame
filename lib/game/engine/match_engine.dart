import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/game/models/card_model.dart';
import 'package:omni_game/services/game_engine_service.dart';

/// 配对判断结果。
enum MatchResult {
  /// 两张卡片 pattern 相同，配对成功。
  matched,

  /// 两张卡片 pattern 不同，配对失败。
  notMatched,

  /// 传入的两张卡片是同一张（id 相同），忽略。
  sameCard,
}

/// 配对引擎。
///
/// 优先使用注入的 [GameEngineService]（C++ 实现）；
/// 若未注入则直接比较 pattern。
class MatchEngine {
  const MatchEngine({GameEngineService? engineService}) : _engineService = engineService;

  final GameEngineService? _engineService;

  /// 判断 [first] 和 [second] 是否匹配，返回 ([MatchResult], 更新后的 [BoardModel])。
  (MatchResult, BoardModel) evaluate(BoardModel board, CardModel first, CardModel second) {
    if (first.id == second.id) {
      return (MatchResult.sameCard, board);
    }

    final isMatch = _engineService != null
        ? _engineService.checkMatch(first.pattern, second.pattern)
        : first.pattern == second.pattern;

    if (isMatch) {
      final next = board.replaceCard(first.markMatched()).replaceCard(second.markMatched());
      return (MatchResult.matched, next);
    }

    final next = board.replaceCard(first.flipDown()).replaceCard(second.flipDown());
    return (MatchResult.notMatched, next);
  }
}
