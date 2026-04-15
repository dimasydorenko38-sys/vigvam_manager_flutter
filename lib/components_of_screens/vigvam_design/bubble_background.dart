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

  const VigVamBackgroundBubble({
    super.key,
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
    _scrollController = PrimaryScrollController.maybeOf(context);
    _scrollController?.addListener(_onScroll);
  }

  void _onScroll() {
    if (mounted) setState(() {}); // Перемальовуємо лише БУЛЬБАШКУ
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Якщо контролера немає, offset = 0
    final double offset = _scrollController?.hasClients == true
        ? _scrollController!.offset
        : 0;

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