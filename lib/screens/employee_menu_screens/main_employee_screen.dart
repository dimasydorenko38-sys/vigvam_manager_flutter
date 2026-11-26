import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/screens/components_screens/my_nav_bar.dart';
import 'package:vigvam_manager/screens/components_screens/role_menu.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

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
    final dataProvider = context.watch<DataProvider>();
    final navItems = accessProvider.currentNavbar;
    final screens = accessProvider.currentScreens;

    final VigVamAppBar appBar = VigVamAppBar(
      showBubble: false,
      title: '${accessProvider.userData.name} ${accessProvider.userData.lastName}',
    );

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
      resizeToAvoidBottomInset: false,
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
                duration: const Duration(milliseconds: animationSpeed - 300),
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
            duration: const Duration(milliseconds: animationSpeed - 300),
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
            child: SizedBox(height: appBarBottom, child: appBar),
          ),

          // 🚀 ШАР 4: Глобальний лоадер із захистом від зависання
          if (dataProvider.isLoading)
            Positioned.fill(
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.9),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      const Text(
                        "Завантаження даних...",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 24),
                      // Кнопка примусового закриття, якщо бекенд мовчить
                      // OutlinedButton.ButtonStyleButton? // або звичайний TextButton / OutlinedButton
                      OutlinedButton(
                        onPressed: () {
                          // Примусово знімаємо прапорець завантаження у провайдері
                          // (або створюєте спеціальний метод у DataProvider, наприклад forceStopLoading())
                          dataProvider.forceStopLoading();
                        },
                        child: const Text("Продовжити роботу"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: MyNavBar(
        isVisible: _isVisibleWidget,
        currentIndex: _currentIndex,
        navItems: navItems,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          context.read<AccessProvider>().selectedScreenIndex = index;
        },
      ),
    );
  }
}

class VigVamIndexStackPage extends StatelessWidget {
  final Widget child;
  const VigVamIndexStackPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // ДОЗВОЛЯЄ скрол завжди
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight + 10,), // Гарантує активацію скролу
          child: child,
        ),
      );
    });
  }
}
