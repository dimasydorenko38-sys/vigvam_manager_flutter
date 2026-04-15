import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_router.dart';

class VigVamDialogs {

  static bool _isDialogShowing = false;
  static void showGlobalConnectError(String message) {
    if (_isDialogShowing) return;
    final context = AppRouter.navigatorKey.currentContext;
    if (context != null) {
      _isDialogShowing = true;
      VigVamDialogs.showErrorDialog(context, message);
      Future.delayed(const Duration(seconds: 5), () {
        _isDialogShowing = false;
      });
    }
  }

  static void showErrorDialog(BuildContext context, String message) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text(
          "Помилка",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              "OK",
              style: TextStyle(color: Color.fromARGB(255, 110, 190, 200)),
            ),
          ),
        ],
      ),
    );
  }


  static void showCustomSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
        backgroundColor: isError
            ? const Color.fromARGB(185, 255, 82, 82)
            : const Color.fromARGB(162, 56, 56, 56),
        behavior: SnackBarBehavior.fixed,
        // margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }


  static Future<void> delayScreen() async { // Додаємо Future
    await Future.delayed(const Duration(milliseconds: 2000));
  }

}