import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vigvam_manager/main%20copy.dart';
import 'package:vigvam_manager/screens/auth/auth_client_screen.dart';
import 'package:vigvam_manager/screens/auth/auth_employee_screen.dart';
import 'package:vigvam_manager/screens/auth/login_screen.dart';
import 'package:vigvam_manager/screens/role_router_screen.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

import '../screens/employee/home_employee_screen.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const String loginScreenUrl = "/login";
  static const String authEmployeeScreenUrl = "authEmployee";
  static const String authClientScreenUrl = "authClient";

  static const String authEmployeeFullUrl = "$loginScreenUrl/$authEmployeeScreenUrl";
  static const String authClientFullUrl = "$loginScreenUrl/$authClientScreenUrl";

  static const String roleRouterScreenUrl = "/";
  static const String employeeHomeScreenUrl = "employee";
  static const String clientHomeScreenUrl = "home";

  static const String employeeHomeScreenFullUrl = "$roleRouterScreenUrl$employeeHomeScreenUrl";
  static const String clientHomeScreenFullUrl = "$roleRouterScreenUrl$clientHomeScreenUrl";


  static GoRouter createRouter(String initialRoute, {bool isDevMode = false}) {
    return GoRouter(
      initialLocation: initialRoute,
      navigatorKey: navigatorKey,
      routes: [
        GoRoute(
          path: loginScreenUrl,
          builder: (context, state) => const LoginScreen(),
          routes: [
            GoRoute(path: authEmployeeScreenUrl, builder: (context, state) => const AuthEmployeeScreen()),
            GoRoute(path: authClientScreenUrl, builder: (context, state) => const AuthClientScreen()),
          ],
        ),
        GoRoute(path: roleRouterScreenUrl,
            builder: (context, state) => const RoleRouterScreen(),
            routes:[
              GoRoute(
                path: '/employee',
                builder: (context, state) => const HomeScreenEmployee(),
                redirect: (context, state) async {
                  if (isDevMode) return null;
                  final token = await StorageService.getToken();
                  if (token == null) return loginScreenUrl;

                  final decoded = JwtDecoder.decode(token);
                  final String scope = decoded['scope'] ?? "";

                  if (scope.contains("CLIENT")) {
                    return clientHomeScreenFullUrl;
                  }
                  return null;
                },
              ),
              GoRoute(
                path: clientHomeScreenUrl,
                builder: (context, state) => const HomeScreen(),
                redirect: (context, state) async {
                  final String? token = await StorageService.getToken();
                  if (token == null) return loginScreenUrl;

                  final decoded = JwtDecoder.decode(token);
                  final String scope = decoded['scope'] ?? "";

                  if (!scope.contains("CLIENT")) return employeeHomeScreenFullUrl;
                  return null;
                },
              ),
            ]),
      ],
      redirect: (context, state) async {
        if (isDevMode) return null;
        final String? token = await StorageService.getToken();
        final String currentLocation = state.matchedLocation;

        final bool isLoginPage = currentLocation == loginScreenUrl;
        final bool isRegistrationPage = currentLocation == authEmployeeFullUrl ||
            currentLocation == authClientFullUrl;

        if (isLoginPage || isRegistrationPage) {
          if (token != null && token.isNotEmpty && !JwtDecoder.isExpired(token)) {
            return roleRouterScreenUrl;
          }
          return null;
        }

        if (token == null || token.isEmpty || JwtDecoder.isExpired(token)) {
          log("DEBUG: No token, redirecting from $currentLocation to login");
          return loginScreenUrl;
        }

        return null;
      },
    );
  }
}
