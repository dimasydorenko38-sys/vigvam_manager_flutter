import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/constants.dart';

import '../service/api/storage_service.dart';
import '../service/employee_service/access_provider.dart';

class RouterByRoleScreen extends StatefulWidget {
  const RouterByRoleScreen({super.key});

  @override
  State<RouterByRoleScreen> createState() => _RouterByRoleScreenState();
}

class _RouterByRoleScreenState extends State<RouterByRoleScreen> {
  Timer? _retryTimer;
  int _secondsRemaining = 15;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthAndInit();
  }

  Future<void> _checkAuthAndInit() async {
    _retryTimer?.cancel();
    final token = await StorageService().getToken();

    if (!mounted) return;

    // 1. Перевірка токена
    if (token == null || token.isEmpty || JwtDecoder.isExpired(token)) {
      context.go(AppRouter.loginScreenUrl);
      return;
    }

    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      String scope = decodedToken['scope'] ?? "";

      if (!scope.contains("CLIENT")) {
        final accessProvider = context.read<AccessProvider>();
        accessProvider.clear();
        await accessProvider.createUserProvider(context);

        if (!mounted) return;
        context.go(AppRouter.employeeHomeScreenFullUrl);
      } else {
        context.go(AppRouter.clientHomeScreenFullUrl);
      }
    } catch (e) {
      debugPrint("Помилка ініціалізації: $e");

      if (e.toString().contains("SocketException") || e.toString().contains("Failed host lookup")) {
        if (mounted) {
          // ВИКЛИКАЄМО МЕТОД, ЯКИЙ ЗАПУСКАЄ ПЕРІОДИЧНИЙ ТАЙМЕР
          _startRetryTimer();
        }
      } else {
        if (mounted) context.go(AppRouter.loginScreenUrl);
      }
    }
  }

  void _startRetryTimer() {
    setState((){
      _isLoading = false;
      _secondsRemaining = 15;});

    _retryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
        _checkAuthAndInit();
      }
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    else {
      return Scaffold(
        body: Padding(
          padding:  VigVamConstants.defaultPaddingScreen,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Не можу завантажити Ваш токен для формування доступів, перевірте інтернет.',
                style: theme.textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Icon(Icons.wifi_off_rounded, color: theme.colorScheme.secondary, size: 60),
              const SizedBox(height: 10),
              Text(
                'Спробую ще раз через: $_secondsRemaining сек.',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary),
              ),
            ],
          ),
        ),
      );
    }
  }
}
