import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:omni_game/game/engine/match_engine.dart';
import 'package:omni_game/game/engine/shuffle_engine.dart';
import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/game/models/card_model.dart';
import 'package:omni_game/services/game_engine_service.dart';
import 'package:omni_game/services/timer_service.dart';

/// 翻牌后等待配对动画的时长。
const Duration kEvaluationDelay = Duration(milliseconds: 800);

/// 分数规则：每配对一次得 10 分，超过 5 次错误每次扣 2 分。
const int kMatchScore = 10;
const int kMismatchPenalty = 2;
const int kPenaltyThreshold = 5;

/// 游戏主控制器（ChangeNotifier，可被 Riverpod / Provider 包装）。
class GameController extends ChangeNotifier {
  GameController({
    GameEngineService? engineService,
    ShuffleEngine? shuffle,
    MatchEngine? match,
    TimerService? timer,
    Duration evaluationDelay = kEvaluationDelay,
  })  : _engineService = engineService,
        _shuffle = shuffle ?? ShuffleEngine(engineService: engineService),
        _match = match ?? MatchEngine(engineService: engineService),
        _timer = timer ?? TimerService(),
        _evaluationDelay = evaluationDelay {
    _timer.ticks.listen(_onTick);
  }

  final GameEngineService? _engineService;
  final ShuffleEngine _shuffle;
  final MatchEngine _match;
  final TimerService _timer;
  final Duration _evaluationDelay;

  late BoardModel _board;
  CardModel? _firstFlipped;
  int _score = 0;
  int _mismatchCount = 0;
  bool _isEvaluating = false;
  bool _isWon = false;

  // ── 公开状态 ──────────────────────────────────────────────

  BoardModel get board => _board;
  CardModel? get firstFlipped => _firstFlipped;
  int get score => _score;
  int get elapsedSeconds => _timer.elapsed;
  bool get isWon => _isWon;
  bool get isEvaluating => _isEvaluating;

  /// 格式化时间字符串（mm:ss）。
  String get elapsedFormatted {
    final m = _timer.elapsed ~/ 60;
    final s = _timer.elapsed % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ── 游戏操作 ──────────────────────────────────────────────

  /// 开始新游戏（也用于重玩）。
  void startNewGame() {
    _timer.reset();
    _board = _shuffle.createShuffledBoard();
    _firstFlipped = null;
    _score = 0;
    _mismatchCount = 0;
    _isEvaluating = false;
    _isWon = false;
    _timer.start();
    notifyListeners();
  }

  /// 玩家点击卡片，[cardId] 为卡片位置索引（0-15）。
  void flipCard(int cardId) {
    if (_isEvaluating || _isWon) return;

    final card = _board.cards[cardId];

    // 忽略：已配对、已翻开、同一张
    if (card.isMatched || card.isFaceUp) return;
    if (_firstFlipped?.id == cardId) return;

    _board = _board.replaceCard(card.flipUp());

    if (_firstFlipped == null) {
      // 翻开第一张
      _firstFlipped = _board.cards[cardId];
      notifyListeners();
    } else {
      // 翻开第二张，进行配对判断
      _isEvaluating = true;
      notifyListeners();
      _evaluate(_firstFlipped!, _board.cards[cardId]);
    }
  }

  // ── 内部逻辑 ──────────────────────────────────────────────

  void _evaluate(CardModel first, CardModel second) {
    Future.delayed(_evaluationDelay, () {
      final (result, nextBoard) = _match.evaluate(_board, first, second);

      _board = nextBoard;
      _firstFlipped = null;
      _isEvaluating = false;

      if (result == MatchResult.matched) {
        _score += kMatchScore;
        if (_board.isComplete) {
          _isWon = true;
          _timer.stop();
        }
      } else if (result == MatchResult.notMatched) {
        _mismatchCount++;
        if (_mismatchCount > kPenaltyThreshold) {
          _score = (_score - kMismatchPenalty).clamp(0, 9999);
        }
      }

      notifyListeners();
    });
  }

  void _onTick(int _) => notifyListeners();

  @override
  void dispose() {
    _timer.dispose();
    _engineService?.dispose();
    super.dispose();
  }
}
