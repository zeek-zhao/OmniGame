/// 游戏阶段枚举。
enum GamePhase {
  /// 等待开始。
  idle,

  /// 游戏进行中。
  playing,

  /// 两张卡片已翻开，等待配对判断动画结束。
  evaluating,

  /// 游戏结束（全部配对）。
  won,
}

/// 当前游戏状态快照，不可变。
class GameState {
  const GameState({
    required this.board,
    required this.phase,
    required this.score,
    required this.elapsedSeconds,
    required this.firstFlipped,
  });

  final dynamic board; // BoardModel — 避免循环导入，在 game_controller.dart 中使用具体类型
  final GamePhase phase;
  final int score;
  final int elapsedSeconds;
  final dynamic firstFlipped; // CardModel? — 当前第一张翻开的卡片

  bool get isPlaying => phase == GamePhase.playing;
  bool get isWon => phase == GamePhase.won;
}
