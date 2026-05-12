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

    if (navItems.length < 2) {
      return SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey.shade300, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(height:65, child: Center(child: Text("Помилка завантаження\nнавігаційного бару", textAlign: TextAlign.center,)))
          ),
        ),
      );
    }

    return AnimatedSlide(
      offset: isVisible ? Offset.zero : const Offset(0, 1.5), // Трохи далі ховаємо через марджини
      duration: const Duration(milliseconds: 900),
      curve: Curves.fastOutSlowIn,
      child: SafeArea(
        top: false,
        child: Padding(
          // Робимо відступи від країв екрана
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: VigVamColors.backgroundColor.withOpacity(0.8), // Можна додати прозорості
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: VigVamConstants.myBorderRadiusDouble,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            // Кліпаємо вміст, щоб BottomNavigationBar не вилазив за закруглені краї
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: SizedBox(
                height: 65, // Твоя ідеальна висота
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 30),
                    width: navItems.length * 80.0,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        canvasColor: Colors.transparent,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        // Стискаємо візуальні відступи
                        visualDensity: VisualDensity.compact,
                      ),
                      child: BottomNavigationBar(
                        currentIndex: currentIndex,
                        onTap: onTap,
                        key: ValueKey('nav_bar_${navItems.length}'),
                        type: BottomNavigationBarType.fixed,
                        selectedItemColor: VigVamColors.primaryThemeColor,
                        unselectedItemColor: const Color.fromARGB(216, 99, 99, 99),
                        // Екстремально компактні шрифти
                        selectedFontSize: 9,
                        unselectedFontSize: 9,
                        selectedLabelStyle: const TextStyle(height: 0.8, fontSize: 9),
                        unselectedLabelStyle: const TextStyle(height: 0.8, fontSize: 9),
                        showSelectedLabels: true,
                        showUnselectedLabels: true,
                        elevation: 0,
                        backgroundColor: Colors.transparent,
                        iconSize: 18, // Трохи менша іконка, щоб вліз текст
                        items: navItems,
                      ),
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


