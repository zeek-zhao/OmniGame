import 'dart:math';

import 'package:flutter/material.dart';
import 'package:omni_game/game/snake/snake_controller.dart';
import 'package:omni_game/services/save_service.dart';

/// 贪吃蛇游戏页面。
class SnakeScreen extends StatefulWidget {
  const SnakeScreen({super.key});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  late final SnakeController _controller;
  final _saveService = SaveService();
  bool _savedGameOver = false;

  @override
  void initState() {
    super.initState();
    _controller = SnakeController()..addListener(_refresh);
    _controller.start();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
    if (_controller.isGameOver && !_savedGameOver) {
      _savedGameOver = true;
      _saveService.saveBest(GameSave(mode: 'snake', score: _controller.score, elapsedSeconds: 0));
    }
  }

  void _restart() {
    _savedGameOver = false;
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OmniGame - 贪吃蛇'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('分数 ${_controller.score}')),
          ),
          IconButton(
            onPressed: _restart,
            icon: const Icon(Icons.refresh),
            tooltip: '重新开始',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: Center(child: _SnakeBoard(controller: _controller))),
          _Controls(onDirection: _controller.turn),
          if (_controller.isGameOver)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton(onPressed: _restart, child: const Text('重新开始')),
            ),
        ],
      ),
    );
  }
}

class _SnakeBoard extends StatelessWidget {
  const _SnakeBoard({required this.controller});

  final SnakeController controller;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: controller.columns / controller.rows,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: controller.columns,
        ),
        itemCount: controller.columns * controller.rows,
        itemBuilder: (context, index) {
          final point = Point(index % controller.columns, index ~/ controller.columns);
          final isHead = controller.snake.isNotEmpty && controller.snake.first == point;
          final isBody = controller.snake.contains(point);
          final isFood = controller.food == point;
          return Container(
            margin: const EdgeInsets.all(1),
            color: isHead
                ? Colors.green.shade900
                : isBody
                    ? Colors.green
                    : isFood
                        ? Colors.red
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
          );
        },
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.onDirection});

  final ValueChanged<SnakeDirection> onDirection;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          IconButton(onPressed: () => onDirection(SnakeDirection.up), icon: const Icon(Icons.keyboard_arrow_up)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                  onPressed: () => onDirection(SnakeDirection.left), icon: const Icon(Icons.keyboard_arrow_left)),
              const SizedBox(width: 32),
              IconButton(
                  onPressed: () => onDirection(SnakeDirection.right), icon: const Icon(Icons.keyboard_arrow_right)),
            ],
          ),
          IconButton(onPressed: () => onDirection(SnakeDirection.down), icon: const Icon(Icons.keyboard_arrow_down)),
        ],
      ),
    );
  }
}
