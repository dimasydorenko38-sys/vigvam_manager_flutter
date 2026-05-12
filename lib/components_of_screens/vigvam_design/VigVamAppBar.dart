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
    double webPositionCorrection = 0;
    if(showInWeb)webPositionCorrection = 80;
    return AppBar(
      title: Text(title, style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),),
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showBubble) ...[
            // ОСНОВНА КУЛЯ
            Positioned(
              top: -420+webPositionCorrection,
              left: -100+webPositionCorrection,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.2, 0.4), // Трохи змістив центр бліку
                    radius: 0.8,
                    colors: [
                      const Color.fromARGB(255, 235, 253, 255), // Світліший центр для об'єму
                      const Color.fromARGB(255, 135, 225, 230),
                      const Color.fromARGB(255, 100, 180, 190), // Темніший край
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 13,
                      offset: const Offset(5, 5),
                    ),
                  ],
                ),
              ),
            ),
            // ДОДАТКОВИЙ "БЛІК" ДЛЯ ОБ'ЄМУ
            Positioned(
              top: -380+webPositionCorrection,
              left: -50+webPositionCorrection,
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
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }


  @override
  Size get preferredSize => Size.fromHeight(backgroundHeight);
}