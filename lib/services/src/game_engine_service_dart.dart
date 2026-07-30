import 'dart:math';

/// 纯 Dart 实现（Web 平台 / 单元测试 stub）。
class GameEngineService {
  GameEngineService({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// 洗牌，返回 [boardSize] 个 pattern 索引（每个 0..boardSize/2-1 出现两次）。
  List<int> shufflePatterns(int boardSize, {int? seed}) {
    final rng = seed != null ? Random(seed) : _random;
    final patterns = List.generate(boardSize, (i) => i ~/ 2);
    for (var i = patterns.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = patterns[i];
      patterns[i] = patterns[j];
      patterns[j] = tmp;
    }
    return patterns;
  }

  /// 判断两个 pattern 是否相同。
  bool checkMatch(int patternA, int patternB) => patternA == patternB;

  /// 版本字符串（用于健康检查）。
  String get version => 'dart-0.3.0';

  void dispose() {}
}
