import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/all_employee_screen/all_employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/children_screens/children_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/clients_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/employee_screens/employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/home_employee_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/notebook_plan/notebook_plan.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/organizations_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_schedule_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/prices_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/settings_screens/settings_employee_screen.dart';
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
      screen: const ScheduleScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Розклад'),
    ),
    ScreenAndNavBar(
      key: "PlanScheduleScreen",
      screen: const PlanScheduleScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'План'),
    ),
    ScreenAndNavBar(
      key: "NotebookPlan",
      screen: const NotebookPlan(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.note_alt_outlined), label: 'Записник'),
    ),
    ScreenAndNavBar(
      key: "Children",
      screen: const ChildrenScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.child_care_outlined), label: "Діти"),
    ),
    ScreenAndNavBar(
      key: "Clients",
      screen: const ClientsScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.face), label: "Клієнти"),
    ),
    ScreenAndNavBar(
      key: "Organizations",
      screen: const OrganizationsScreen(),
      navItem: const BottomNavigationBarItem(icon: Icon(Icons.roofing_sharp), label: 'Філія'),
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
  static const String defaultDash = "\u2014"; // Довге тире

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

  // static DateTime parseDate(String? dateStr, {DateTime? fallback}) {
  //   if (dateStr == null || dateStr.trim().isEmpty) {
  //     return fallback ?? DateTime.now();
  //   }
  //
  //   try {
  //     // 1. Якщо дата у форматі з крапками або дефісами типу "11.11.2021" або "11-11-2021"
  //     if (dateStr.contains('.') || (dateStr.contains('-') && dateStr.indexOf('-') == 2)) {
  //       final separator = dateStr.contains('.') ? '.' : '-';
  //       final parts = dateStr.split(separator);
  //
  //       if (parts.length == 3) {
  //         final day = int.parse(parts[0]);
  //         final month = int.parse(parts[1]);
  //         final year = int.parse(parts[2]);
  //         return DateTime(year, month, day);
  //       }
  //     }
  //     return DateTime.parse(dateStr);
  //   } catch (e) {
  //     log("Помилка парсингу дати '$dateStr': $e");
  //     return fallback ?? DateTime.now();
  //   }
  // }
}
