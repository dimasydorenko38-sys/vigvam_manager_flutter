import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:provider/provider.dart';

import '../service/api/storage_service.dart';
import '../service/employee_service/access_provider.dart';
import 'auth/login_screen.dart';

class RoleRouterScreen extends StatelessWidget {
  const RoleRouterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: StorageService.getToken(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final token = snapshot.data;
        if (token == null || token == "" || JwtDecoder.isExpired(token)) {
          return const LoginScreen();
        }

        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        String scope = decodedToken['scope'];

        // ОТУТ МАГІЯ: Перевіряємо, де ми зараз знаходяться
        final String currentLocation = GoRouterState.of(context).matchedLocation;

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!context.mounted) return;

          if (!scope.contains("CLIENT")) {
            // 1. ЗАВАНТАЖУЄМО ДАНІ ПЕРЕД ПЕРЕХОДОМ
            // Викликаємо ініціалізацію прав для співробітника
            await context.read<AccessProvider>().createUserProvider();

            if (!context.mounted) return;

            // 2. РЕДІРЕКТИМО ТІЛЬКИ ПІСЛЯ ТОГО, ЯК ПРОВАЙДЕР НАПОВНЕНИЙ
            if (currentLocation != AppRouter.employeeHomeScreenFullUrl) {
              context.go(AppRouter.employeeHomeScreenFullUrl);
            }
          } else {
            // Редіректимо ТІЛЬКИ якщо ми ще не там
            if (currentLocation != AppRouter.clientHomeScreenFullUrl) {
              context.go(AppRouter.clientHomeScreenFullUrl);
            }
          }
        });

        // Важливо: якщо ми вже на цільовому шляху, FutureBuilder має щось відобразити.
        // Оскільки це вкладений роут, ми повертаємо Scaffold з IndexedStack або просто Outlet.
        // Але у випадку вкладеності в GoRouter, батько має повернути state.child або подібне.
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}