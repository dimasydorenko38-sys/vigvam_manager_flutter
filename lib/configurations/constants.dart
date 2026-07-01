import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/all_employee_screen/all_employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/employee_screens/employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/home_employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/organizations_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/prices_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/settings_screens/settings_employee_screen.dart';

import '../gemeni schedule.dart';
import '../service/employee_service/access_provider.dart';

class VigVamConstants {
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
      key: "ScheduleScreen",
      screen: const VigVamApp(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Розклад'),
    ),
    ScreenAndNavBar(
      key: "Organizations",
      screen: const OrganizationsScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.roofing_sharp), label: 'Філії'),
    ),
    ScreenAndNavBar(
      key: "Prices",
      screen: const PricesScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.price_change_outlined), label: 'Прайс'),
    ),
    ScreenAndNavBar(
      key: "Employee",
      screen: const EmployeeScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.supervisor_account), label: 'Спеціалісти'),
    ),
    ScreenAndNavBar(
      key: "AllEmployee",
      screen: const AllEmployeeScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.supervised_user_circle_outlined), label: 'Персонал'),
    ),
  ];
}

class VigVamColors {
  VigVamColors._();

  static const Color primaryThemeColor = Color.fromRGBO(2, 132, 118, 1.0);
  // static const Color backgroundColor = Color.fromARGB(255, 242, 237, 255);
  static const Color backgroundColor = Colors.white;
  static const Color primaryTextColor = primaryThemeColor;
  static const Color accentColorOrange = Color.fromRGBO(246, 150, 6, 1.0);
}

class VigVamRefactor {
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

  static String formatDateToString (DateTime? pickedDate){
    if(pickedDate == null) return "–";
    String day = pickedDate.day.toString().padLeft(2, '0');
    String month = pickedDate.month.toString().padLeft(2, '0');
    String year = pickedDate.year.toString();
    String hours = pickedDate.hour.toString();
    String min = pickedDate.minute.toString();
    return "$day.$month.$year ($hours:$min)";
  }
}
