// import 'package:flutter/material.dart';
//
// class VigVamBackgroundBubble extends StatelessWidget {
//   final double? top;
//   final double? bottom;
//   final double? left;
//   final double? right;
//   final double size;
//
//   const VigVamBackgroundBubble({
//     super.key,
//     this.top,
//     this.bottom = 40,   // Значення за замовчуванням, як у твоєму коді
//     this.left,
//     this.right = -60,   // Значення за замовчуванням
//     this.size = 200,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: top,
//       bottom: bottom,
//       left: left,
//       right: right,
//       child: Container(
//         width: size,
//         height: size,
//         decoration: const BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: RadialGradient(
//             center: Alignment(-0.3, -0.3),
//             radius: 1.0,
//             colors: [
//               Color.fromARGB(200, 220, 252, 255),
//               Color.fromARGB(150, 135, 225, 230),
//               Color.fromARGB(180, 100, 180, 190),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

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
    this.speedFactor = 0.55,
  });

  @override
  State<VigVamBackgroundBubble> createState() => _VigVamBackgroundBubbleState();
}

class _VigVamBackgroundBubbleState extends State<VigVamBackgroundBubble> {
  ScrollController? _scrollController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Якщо контролер передано явно — беремо його, якщо ні — шукаємо системний
    _scrollController = widget.scrollController ?? PrimaryScrollController.maybeOf(context);
    _scrollController?.addListener(_onScroll);
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   // 1. Спочатку знімаємо старий лісенер, якщо він був
  //   _scrollController?.removeListener(_onScroll);
  //
  //   // 2. Шукаємо контролер у контексті
  //   _scrollController = PrimaryScrollController.maybeOf(context);
  //
  //   // 3. Додаємо лісенер тільки якщо контролер є
  //   _scrollController?.addListener(_onScroll);
  // }

  void _onScroll() {
    // 4. ДОДАЄМО ПЕРЕВІРКУ hasClients
    // Це критично, щоб не отримати помилку, коли контролер "відв'язався"
    if (mounted && _scrollController != null && _scrollController!.hasClients) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 5. Безпечне отримання офсету
    double offset = 0;
    try {
      if (_scrollController != null && _scrollController!.hasClients) {
        offset = _scrollController!.offset;
      }
    } catch (_) {
      offset = 0; // На випадок, якщо Flutter ще не встиг приєднати клієнта
    }
    return Positioned(
      top: widget.top,
      bottom: (widget.bottom ?? 0) + (offset * widget.speedFactor),
      left: widget.left,
      right: widget.right,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.3, -0.3),
            radius: 1.0,
            colors: [
              Color.fromARGB(200, 220, 252, 255),
              Color.fromARGB(150, 135, 225, 230),
              Color.fromARGB(180, 100, 180, 190),
            ],
          ),
        ),
      ),
    );
  }
}