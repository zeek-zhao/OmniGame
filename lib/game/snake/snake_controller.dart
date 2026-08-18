import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

/// 移动方向。
enum SnakeDirection { up, right, down, left }

/// 贪吃蛇游戏状态。
class SnakeController extends ChangeNotifier {
  SnakeController({Random? random, this.columns = 12, this.rows = 20}) : _random = random ?? Random();

  final Random _random;
  final int columns;
  final int rows;
  Timer? _timer;
  List<Point<int>> _snake = const [];
  Point<int>? _food;
  SnakeDirection _direction = SnakeDirection.right;
  SnakeDirection _queuedDirection = SnakeDirection.right;
  int _score = 0;
  bool _isGameOver = false;

  List<Point<int>> get snake => List.unmodifiable(_snake);
  Point<int>? get food => _food;
  SnakeDirection get direction => _direction;
  int get score => _score;
  bool get isGameOver => _isGameOver;
  bool get isPlaying => _snake.isNotEmpty && !_isGameOver;

  /// 开始或重置游戏。
  void start() {
    _timer?.cancel();
    _snake = [Point(columns ~/ 2, rows ~/ 2), Point(columns ~/ 2 - 1, rows ~/ 2)];
    _direction = SnakeDirection.right;
    _queuedDirection = SnakeDirection.right;
    _score = 0;
    _isGameOver = false;
    _spawnFood();
    _timer = Timer.periodic(const Duration(milliseconds: 180), (_) => step());
    notifyListeners();
  }

  /// 设置方向，禁止立即反向。
  void turn(SnakeDirection next) {
    final isOpposite = (_direction == SnakeDirection.up && next == SnakeDirection.down) ||
        (_direction == SnakeDirection.down && next == SnakeDirection.up) ||
        (_direction == SnakeDirection.left && next == SnakeDirection.right) ||
        (_direction == SnakeDirection.right && next == SnakeDirection.left);
    if (!isOpposite) _queuedDirection = next;
  }

  /// 推进一格，单元测试和游戏计时器共用。
  void step() {
    if (!isPlaying) return;
    _direction = _queuedDirection;
    final head = _snake.first;
    final next = switch (_direction) {
      SnakeDirection.up => Point(head.x, head.y - 1),
      SnakeDirection.right => Point(head.x + 1, head.y),
      SnakeDirection.down => Point(head.x, head.y + 1),
      SnakeDirection.left => Point(head.x - 1, head.y),
    };

    final hitsWall = next.x < 0 || next.x >= columns || next.y < 0 || next.y >= rows;
    final hitsSelf = _snake.contains(next);
    if (hitsWall || hitsSelf) {
      _isGameOver = true;
      _timer?.cancel();
      notifyListeners();
      return;
    }

    final grows = next == _food;
    _snake = [next, ..._snake];
    if (grows) {
      _score += 10;
      _spawnFood();
    } else {
      _snake = _snake.sublist(0, _snake.length - 1);
    }
    notifyListeners();
  }

  void _spawnFood() {
    final available = <Point<int>>[];
    for (var x = 0; x < columns; x++) {
      for (var y = 0; y < rows; y++) {
        final point = Point(x, y);
        if (!_snake.contains(point)) available.add(point);
      }
    }
    _food = available.isEmpty ? null : available[_random.nextInt(available.length)];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
