import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:vigvam_manager/screens/employee/indexed_stack/home_employee_screen.dart';
import 'package:vigvam_manager/screens/employee/indexed_stack/organizations_screen.dart';
import 'package:vigvam_manager/screens/employee/indexed_stack/settings_screens/settings_employee_screen.dart';

import '../gemeni schedule.dart';
import '../screens/employee/main_employee_screen.dart';
import '../service/employee_service/access_provider.dart';

class VigVamConstants{
  static const String businessName = "VigVam.Space";
  static const String appName = "VigVam.Manager";
  static const double defaultPadding = 16.0;
  static const String logoVigVam = 'assets/images/logoVigVam.png';
  static const defaultPaddingScreen = EdgeInsets.symmetric(horizontal: 16);
  static final myBorderRadiusDouble = 30.0;
  static final myBorderRadius = BorderRadius.circular(myBorderRadiusDouble);

  static final List<ScreenAndNavBar> pageRegistry = [
    ScreenAndNavBar(
      key: "Home",
      screen: const HomeEmployeeScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Головна'),
    ),
    ScreenAndNavBar(
      key: "Settings",
      screen: const SettingsEmployeeScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Налаштування'),
    ),


    ScreenAndNavBar(
      key: "Organizations",
      screen: const OrganizationsScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.roofing_sharp), label: 'Філії'),
    ),
    ScreenAndNavBar(
      key: "ScheduleScreen",
      screen: const VigVamApp(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Розклад'),
    ),

  ];
}

class VigVamColors {
  VigVamColors._();
  static const Color primaryThemeColor = Color.fromRGBO(61, 168, 163, 1.0);
  static const Color backgroundColor = Color.fromARGB(255, 242, 237, 255);
  static const Color primaryTextColor = Color.fromRGBO(45, 136, 132, 1.0);
  static const Color accentColorOrange = Color.fromRGBO(246, 150, 6, 1.0);

}

class VigVamRefactorForBackend{
  static String formatDateForBackend(String date) {
    try {
      List<String> parts = date.split('.');
      if (parts.length == 3) {
        return "${parts[2]}-${parts[1]}-${parts[0]}";
      }
    } catch (e) {
      log("Date format error: $e");
    }
    return date;
  }
}





