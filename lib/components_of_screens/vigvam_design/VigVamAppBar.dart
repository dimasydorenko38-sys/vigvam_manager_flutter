// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// class VigVamAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final double backgroundHeight;
//   final bool showBubble;
//   final bool showInWeb;
//   final String title;
//
//   const VigVamAppBar({
//     super.key,
//     this.title = "",
//     this.backgroundHeight = 35.0,
//     this.showBubble = true,
//     this.showInWeb = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     double webPositionCorrection = 0;
//     if (showInWeb) webPositionCorrection = 80;
//
//     return AppBar(
//       title: Text(
//         title,
//         style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
//       ),
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       scrolledUnderElevation: 0,
//       flexibleSpace: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           if (showBubble) ...[
//             // ОСНОВНА КУЛЯ
//             Positioned(
//               top: -420 + webPositionCorrection,
//               left: -100 + webPositionCorrection,
//               child: Container(
//                 width: 500,
//                 height: 500,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     center: const Alignment(-0.2, 0.4),
//                     radius: 0.8,
//                     colors: [
//                       theme.colorScheme.primary.withOpacity(0.12),
//                       theme.colorScheme.primary.withOpacity(0.35),
//                       theme.colorScheme.primary.withOpacity(0.55),
//                     ],
//                   ),
//                   boxShadow: [
//                     // 🚀 ЕФЕКТ "ВИСІННЯ НАД ДОДАТКОМ":
//                     // Зміщуємо тінь суворо вниз (Y = 12), збільшуємо радіус розмиття до 28,
//                     // і беремо реальний напівпрозорий темний колір, щоб створити чітку межу розділення шарів.
//                     BoxShadow(
//                       color: const Color.fromRGBO(30, 25, 45, 0.18),
//                       blurRadius: 28,
//                       spreadRadius: 2,
//                       offset: const Offset(0, 12),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // ДОДАТКОВИЙ "БЛІК" ДЛЯ ОБ'ЄМУ
//             Positioned(
//               top: -380 + webPositionCorrection,
//               left: -50 + webPositionCorrection,
//               child: Container(
//                 width: 200,
//                 height: 200,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       Colors.white.withOpacity(0.4),
//                       Colors.white.withOpacity(0),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ],
//       ),
//       systemOverlayStyle: SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
//       ),
//     );
//   }
//
//   @override
//   Size get preferredSize => Size.fromHeight(backgroundHeight);
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VigVamAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double backgroundHeight;
  final bool showBubble;
  final bool showInWeb;
  final String title;

  const VigVamAppBar({
    super.key,
    this.title = "",
    this.backgroundHeight = 35.0,
    this.showBubble = true,
    this.showInWeb = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    double webPositionCorrection = 0;
    if (showInWeb) webPositionCorrection = 80;

    return AppBar(
      title: Text(
        title,
        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showBubble) ...[
            // 🚀 ОСНОВНА КУЛЯ (Матова, світліша ліворуч, темніша праворуч)
            Positioned(
              top: -420 + webPositionCorrection,
              left: -100 + webPositionCorrection,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    // 🌟 Направляємо блік ліворуч-вниз, щоб видима частина кулі зліва була світлою
                    center: const Alignment(-0.3, 0.4),
                    radius: 0.75,
                    colors: [
                      // Ліворуч: Яскравий глянцевий відблиск
                      Color.lerp(Colors.white, theme.colorScheme.primary, 0.15)!,
                      // Середина: Твоя рідна фірмова бірюза
                      theme.colorScheme.primary,
                      // Праворуч: Глибокий тіньовий завал у бік фіолетово-чорного
                      Color.lerp(theme.colorScheme.primary, const Color(0xFF1E192D), 0.35)!,
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                  boxShadow: [
                    // Потужна 3D-тінь, яка відкидається вниз на картки додатка
                    BoxShadow(
                      color: theme.colorScheme.shadow.withOpacity(0.6),
                      blurRadius: 20,
                      spreadRadius: 0.5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            // ДОДАТКОВИЙ "БЛІК" ДЛЯ ОБ'ЄМУ
            Positioned(
              top: -380 + webPositionCorrection,
              left: -50 + webPositionCorrection,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.4),
                      Colors.white.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(backgroundHeight);
}