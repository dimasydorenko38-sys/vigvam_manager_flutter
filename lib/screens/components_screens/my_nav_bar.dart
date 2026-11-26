import 'package:flutter/material.dart';

import '../../configurations/constants.dart';

class MyNavBar extends StatelessWidget {
  final bool isVisible;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BottomNavigationBarItem> navItems;


  const MyNavBar({super.key, required this.isVisible, required this.currentIndex, required this.onTap, required this.navItems});

  @override
  Widget build(BuildContext context) {
    // 🚀 ПІДКЛЮЧАЄМО ТЕМУ
    final theme = Theme.of(context);
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    if (navItems.length < 2) {
      return SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5), width: 0.5)),
          ),
          child: const SafeArea(
              top: false,
              child: SizedBox(
                  height: 80,
                  child: Center(
                      child: Text("Помилка завантаження\nнавігаційного бару", textAlign: TextAlign.center)
                  )
              )
          ),
        ),
      );
    }

    return AnimatedSlide(
      offset: (isVisible && !isKeyboardOpen) ? Offset.zero : const Offset(0, 1.5),
      // offset: isVisible ? Offset.zero : const Offset(0, 1.5),
      duration: const Duration(milliseconds: 900),
      curve: Curves.fastOutSlowIn,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              // 🎨 Використовуємо surface з теми замість константи
              color: theme.colorScheme.surface.withOpacity(0.8),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: VigVamConstants.myBorderRadiusDouble,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 30),
                  width: navItems.length * 80.0,
                  child: Theme(
                    data: theme.copyWith(
                      canvasColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: BottomNavigationBar(
                      currentIndex: currentIndex,
                      onTap: onTap,
                      type: BottomNavigationBarType.fixed,
                      selectedItemColor: theme.colorScheme.primary,
                      unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.6),
                      selectedFontSize: 9,
                      unselectedFontSize: 9,
                      selectedLabelStyle: const TextStyle(height: 0.6, fontSize: 9),
                      unselectedLabelStyle: const TextStyle(height: 0.6, fontSize: 9),
                      showSelectedLabels: true,
                      showUnselectedLabels: true,
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      iconSize: 16,
                      items: navItems,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


