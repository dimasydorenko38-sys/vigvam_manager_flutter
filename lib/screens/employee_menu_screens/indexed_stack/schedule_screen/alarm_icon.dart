import 'package:flutter/material.dart';

class AlarmIconWidget extends StatefulWidget {
  final VoidCallback onPressed;

  const AlarmIconWidget({super.key, required this.onPressed});

  @override
  State<AlarmIconWidget> createState() => _AlarmIconWidgetState();
}

class _AlarmIconWidgetState extends State<AlarmIconWidget>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {

  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _colorAnimation = ColorTween(
      begin: Colors.amber,
      end: Colors.red,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TickerMode(
      enabled: TickerMode.of(context),
      child: RepaintBoundary(
        child: ScaleTransition(
          scale: _scaleAnimation, // Нативна анімація масштабу без builder-у!
          child: AnimatedBuilder(
            animation: _colorAnimation, // Анімуємо тільки колір окремо
            builder: (context, child) {
              return IconButton(
                onPressed: widget.onPressed,
                icon: Icon(
                  Icons.local_fire_department_rounded,
                  color: _colorAnimation.value,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}