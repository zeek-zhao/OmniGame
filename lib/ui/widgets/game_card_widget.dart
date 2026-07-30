import 'package:flutter/material.dart';
import 'package:omni_game/game/models/card_model.dart';

/// 游戏卡片 Widget，支持缩放翻转动画（AnimatedSwitcher）。
class GameCardWidget extends StatelessWidget {
  const GameCardWidget({
    super.key,
    required this.card,
    required this.onTap,
    this.size = 72.0,
  });

  final CardModel card;
  final VoidCallback onTap;
  final double size;

  static const _emojis = ['🎮', '🎯', '🎲', '🃏', '🎪', '🎨', '🎭', '🎬'];

  String _patternEmoji(int pattern) => _emojis[pattern % _emojis.length];

  @override
  Widget build(BuildContext context) {
    final isInteractive = card.isFaceDown && !card.isMatched;
    return GestureDetector(
      onTap: isInteractive ? onTap : null,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
        child: card.isFaceDown ? _buildBack() : _buildFront(),
      ),
    );
  }

  Widget _buildBack() {
    return _CardFace(
      key: const ValueKey<String>('back'),
      size: size,
      color: const Color(0xFF6750A4),
      child: const Icon(Icons.question_mark, color: Colors.white, size: 28),
    );
  }

  Widget _buildFront() {
    return _CardFace(
      key: ValueKey<String>('front-${card.id}'),
      size: size,
      color: card.isMatched ? const Color(0xFF2E7D32) : const Color(0xFFF5F0FF),
      child: Text(
        _patternEmoji(card.pattern),
        style: const TextStyle(fontSize: 32),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    super.key,
    required this.size,
    required this.color,
    required this.child,
  });

  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}
