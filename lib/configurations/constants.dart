import 'dart:developer';

import 'package:flutter/material.dart';

class VigVamConstants{
  static const String businessName = "VigVam.Space";
  static const String appName = "VigVam.Manager";
  static const double defaultPadding = 16.0;
  static const String logoVigVam = 'assets/images/logoVigVam.png';
  static const defaultPaddingScreen = EdgeInsets.symmetric(horizontal: 30);
  static final myBorderRadiusDouble = 30.0;
  static final myBorderRadius = BorderRadius.circular(myBorderRadiusDouble);
}

class VigVamColors {
  VigVamColors._();
  static const Color primaryThemeColor = Color.fromRGBO(70, 193, 189, 1);
  static const Color backgroundColor = Color.fromARGB(255, 242, 237, 255);
  static const Color primaryTextColor = Color.fromRGBO(45, 136, 132, 1.0);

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





