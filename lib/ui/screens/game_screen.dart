import 'package:flutter/material.dart';
import 'package:omni_game/game/controllers/game_controller.dart';
import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/services/save_service.dart';
import 'package:omni_game/ui/widgets/game_card_widget.dart';

/// 游戏主界面。
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  final _saveService = SaveService();
  bool _victoryShown = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _controller.addListener(_onStateChange);
    _controller.startNewGame();
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
    if (_controller.isWon && !_victoryShown) {
      _victoryShown = true;
      _saveService.saveBest(
        GameSave(mode: 'memory', score: _controller.score, elapsedSeconds: _controller.elapsedSeconds),
      );
      _showVictoryDialog();
    }
    if (!_controller.isWon) _victoryShown = false;
  }

  void _showVictoryDialog() {
    // 延迟一帧确保 UI 已更新
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => VictoryDialog(
          score: _controller.score,
          elapsed: _controller.elapsedFormatted,
          onReplay: () {
            Navigator.of(context).pop();
            _victoryShown = false;
            _controller.startNewGame();
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EFF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
        title: const Text('OmniGame — 记忆翻牌'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重玩',
            onPressed: _controller.startNewGame,
          ),
        ],
      ),
      body: Column(
        children: [
          _ScoreBar(
            score: _controller.score,
            elapsed: _controller.elapsedFormatted,
            matched: _controller.board.matchedPairs,
          ),
          Expanded(
            child: Center(
              child: _BoardGrid(
                board: _controller.board,
                onCardTap: _controller.flipCard,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 分数条 ─────────────────────────────────────────────────

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.score, required this.elapsed, required this.matched});

  final int score;
  final String elapsed;
  final int matched;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      color: const Color(0xFFEDE9F6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Stat(label: '分数', value: '$score'),
          _Stat(label: '时间', value: elapsed),
          _Stat(label: '进度', value: '$matched / $kTotalPairs'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ── 棋盘网格 ───────────────────────────────────────────────

class _BoardGrid extends StatelessWidget {
  const _BoardGrid({required this.board, required this.onCardTap});

  final BoardModel board;
  final void Function(int) onCardTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardSize = (screenWidth - 48 - 3 * 12) / 4;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: board.cards.length,
        itemBuilder: (context, index) => GameCardWidget(
          card: board.cards[index],
          onTap: () => onCardTap(index),
          size: cardSize.clamp(60.0, 90.0),
        ),
      ),
    );
  }
}

// ── 胜利对话框 ─────────────────────────────────────────────

class VictoryDialog extends StatelessWidget {
  const VictoryDialog({
    super.key,
    required this.score,
    required this.elapsed,
    required this.onReplay,
  });

  final int score;
  final String elapsed;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Text('🎉 '),
          Text('游戏完成！'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('最终分数：$score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('用时：$elapsed', style: const TextStyle(fontSize: 16, color: Colors.black54)),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: onReplay,
          child: const Text('再来一局'),
        ),
      ],
    );
  }
}
