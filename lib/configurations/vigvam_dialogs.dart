import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_router.dart';
import 'constants.dart';

class VigVamDialogs {

  static bool _isDialogShowing = false;

  static void showGlobalConnectError(String message) {
    if (_isDialogShowing) return;
    _isDialogShowing = true;
    final context = AppRouter.navigatorKey.currentContext;
    if (context != null) {
      _isDialogShowing = true;
      VigVamDialogs.showErrorDialog(context, message);
      Future.delayed(const Duration(seconds: 5), () {
        _isDialogShowing = false;
      });
    }
  }

  static void showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Користувач не може закрити клацанням поза діалогом
      builder: (BuildContext context) {
        // PopScope запобігає закриттю кнопкою "Назад" на Android
        return PopScope(
          canPop: false,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: VigVamConstants.myBorderRadius,
              ),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(VigVamColors.primaryThemeColor),
                strokeWidth: 5,
              ),
            ),
          ),
        );
      },
    );
  }

  // Метод для закриття лоадера
  static void hideLoading(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  static Future<void> showErrorDialog(BuildContext context, String message) {
    return showCupertinoDialog(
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
    final theme = Theme.of(context);
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: MediaQuery.of(context).padding.bottom + 11,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 200),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isError
                    ? theme.colorScheme.error
                    : theme.colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isError
                      ? theme.colorScheme.onError
                      : theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(milliseconds: 2000), () {
      overlayEntry.remove();
    });
  }


  static Future<void> delayScreen() async {
    await Future.delayed(const Duration(milliseconds: 2000));
  }

}