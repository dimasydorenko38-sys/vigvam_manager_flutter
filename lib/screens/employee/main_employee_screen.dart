
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/screens/components_screens/my_nav_bar.dart';
import 'package:vigvam_manager/screens/components_screens/role_menu.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';


class MainScreenEmployee extends StatefulWidget {
  const MainScreenEmployee({super.key});

  @override
  State<MainScreenEmployee> createState() => _MainScreenEmployeeState();
}

class _MainScreenEmployeeState extends State<MainScreenEmployee> {
  int _currentIndex = 0;
  bool _isVisibleWidget = kIsWeb ? true : true;

  @override
  Widget build(BuildContext context) {
    final accessProvider = context.watch<AccessProvider>();
    final navItems = accessProvider.currentNavbar;
    final screens = accessProvider.currentScreens;

    final VigVamAppBar appBar = VigVamAppBar(showBubble: false, title: '${accessProvider.userData.name} ${accessProvider.userData.lastName}');

    final double appBarBottom = MediaQuery.of(context).padding.top + appBar.preferredSize.height;
    const double roleMenuHeight = RoleMenu.roleMenuHeight;
    const double gap = 5.0;
    final double totalContentPadding = appBarBottom + roleMenuHeight + gap;
    const int animationSpeed = kIsWeb ? 0 : 900;

    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }


    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Stack(
        children: [
          // ШАР 1: Контент (IndexedStack)
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification) {
                  final double pixels = notification.metrics.pixels;
                  final double delta = notification.scrollDelta!;
                  if (delta > 0.5 && _isVisibleWidget && pixels > 5) {
                    setState(() => _isVisibleWidget = kIsWeb ? true : false);
                  } else if ((delta < -120.0 || pixels <= 0) && !_isVisibleWidget) {
                    setState(() => _isVisibleWidget = true);
                  }
                }
                return false;
              },
              child: AnimatedPadding(
                duration: const Duration(milliseconds: animationSpeed-300),
                curve: Curves.easeInOut,
                padding: EdgeInsets.only(
                  top: _isVisibleWidget ? totalContentPadding : 0,
                  // bottom: _isVisibleWidget ? 100 : 0,
                ),
                child: IndexedStack(index: _currentIndex, children: screens),
              ),
            ),
          ),
          // ШАР 2: Кнопки (RoleMenu)
          AnimatedPositioned(
            duration: const Duration(milliseconds: animationSpeed-300),
            curve: Curves.easeInOut,
            // Кнопки притиснуті точно до низу Апбару
            top: _isVisibleWidget ? appBarBottom : -(appBarBottom + roleMenuHeight),
            left: 0,
            right: 0,
            child: RoleMenu(isVisible: _isVisibleWidget),
          ),

          //Шар 3: appBar
          AnimatedPositioned(
            duration: const Duration(milliseconds: animationSpeed),
            curve: Curves.easeInOut,
            top: _isVisibleWidget ? 0 : -appBarBottom,
            left: 0,
            right: 0,
            child: SizedBox(
              height: appBarBottom,
              child: appBar,
            ),
          ),
        ],
      ),
      bottomNavigationBar: MyNavBar(
        isVisible: _isVisibleWidget,
        currentIndex: _currentIndex,
        navItems: navItems,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class ScrollTest extends StatelessWidget {
  const ScrollTest({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          children: [
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
            Container(height: 20, color: Colors.blue),
            Container(height: 80, color: Colors.amberAccent),
          ],
        ),
      ),
    );
  }
}