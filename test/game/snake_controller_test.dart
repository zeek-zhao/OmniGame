import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/game/snake/snake_controller.dart';

void main() {
  group('SnakeController', () {
    late SnakeController controller;

    setUp(() {
      controller = SnakeController(random: Random(1), columns: 8, rows: 8);
      controller.start();
    });

    tearDown(() => controller.dispose());

    test('should_start_with_two_segments_and_zero_score', () {
      expect(controller.snake.length, 2);
      expect(controller.score, 0);
      expect(controller.isGameOver, isFalse);
      expect(controller.food, isNotNull);
    });

    test('should_move_one_cell_when_step', () {
      final oldHead = controller.snake.first;
      controller.step();
      expect(controller.snake.first, Point(oldHead.x + 1, oldHead.y));
    });

    test('should_reject_immediate_reverse', () {
      controller.turn(SnakeDirection.left);
      controller.step();
      expect(controller.direction, SnakeDirection.right);
    });

    test('should_allow_perpendicular_turn', () {
      controller.turn(SnakeDirection.up);
      controller.step();
      expect(controller.direction, SnakeDirection.up);
    });

    test('should_end_when_hitting_wall', () {
      final stepsToWall = 8 - controller.snake.first.x;
      for (var i = 0; i < stepsToWall; i++) {
        controller.step();
      }
      expect(controller.isGameOver, isTrue);
      expect(controller.isPlaying, isFalse);
    });

    test('should_stop_after_game_over', () {
      final stepsToWall = 8 - controller.snake.first.x;
      for (var i = 0; i < stepsToWall; i++) {
        controller.step();
      }
      final score = controller.score;
      controller.step();
      expect(controller.score, score);
    });

    test('should_reset_state_on_start', () {
      controller.turn(SnakeDirection.up);
      controller.step();
      controller.start();
      expect(controller.snake.length, 2);
      expect(controller.direction, SnakeDirection.right);
      expect(controller.score, 0);
      expect(controller.isGameOver, isFalse);
    });
  });
}
