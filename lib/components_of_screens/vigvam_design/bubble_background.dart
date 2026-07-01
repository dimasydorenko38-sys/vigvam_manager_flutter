import 'package:flutter/material.dart';

class VigVamBackgroundBubble extends StatefulWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final double speedFactor;
  final ScrollController? scrollController;

  const VigVamBackgroundBubble({
    super.key,
    this.scrollController,
    this.top,
    this.bottom = 35,
    this.left,
    this.right = -60,
    this.size = 200,
    this.speedFactor = 0.4, // Трохи зменшив швидкість для більш плавного та глибокого паралаксу
  });

  @override
  State<VigVamBackgroundBubble> createState() => _VigVamBackgroundBubbleState();
}

class _VigVamBackgroundBubbleState extends State<VigVamBackgroundBubble> {
  ScrollController? _scrollController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Шукаємо або кастомний, або первинний скрол-контролер екрана
    _scrollController = widget.scrollController ?? PrimaryScrollController.maybeOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Перевіряємо, чи є взагалі контролер. Якщо немає — рендеримо статичну бульбашку
    if (_scrollController == null) {
      return _buildPositionedBubble(0, theme);
    }

    // 🚀 Замість setState використовуємо AnimatedBuilder, передаючи сам скрол-контролер як Listenable об'єкт.
    // Це дозволяє рухати ТІЛЬКИ Positioned, не чіпаючи рендер карт або списків!
    return AnimatedBuilder(
      animation: _scrollController!,
      builder: (context, child) {
        double offset = 0;
        if (_scrollController!.hasClients) {
          offset = _scrollController!.offset;
        }
        return _buildPositionedBubble(offset, theme);
      },
    );
  }

  Widget _buildPositionedBubble(double offset, ThemeData theme) {
    return Positioned(
      top: widget.top,
      // Розрахунок зміщення для паралаксу
      bottom: widget.bottom != null ? widget.bottom! + (offset * widget.speedFactor) : null,
      left: widget.left,
      right: widget.right,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // 🚀 Робимо благородний, м'який та глибокий градієнт на основі брендового кольору
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.3),
            radius: 0.8,
            colors: [
              // Ефект глянцевого бліку: білий з високою прозорістю
              Colors.white.withOpacity(0.45),
              // Основне тіло бульбашки — твій фірмовий бірюзовий колір (але розмитий)
              theme.colorScheme.primary.withOpacity(0.5),
              // М'яке згасання краю бульбашки до повного розчинення в повітрі
              theme.colorScheme.primary.withOpacity(0.3),
            ],
            stops: const [0.0, 0.6, 1.0], // Плавний розподіл шарів градієнта
          ),
        ),
      ),
    );
  }
}