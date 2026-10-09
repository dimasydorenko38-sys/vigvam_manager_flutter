import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:vigvam_manager/main%20copy.dart';
import 'package:vigvam_manager/screens/auth/auth_client_screen.dart';
import 'package:vigvam_manager/screens/auth/auth_employee_screen.dart';
import 'package:vigvam_manager/screens/auth/login_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/settings_screens/organization_super_admin_panel_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/settings_screens/personal_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/settings_screens/service_type_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/screens/router_by_role_screen.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

import '../screens/employee_menu_screens/indexed_stack/settings_screens/clients_super_admin_screen.dart';


class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const String loginScreenUrl = "/login";
  static const String authEmployeeScreenUrl = "authEmployee";
  static const String authClientScreenUrl = "authClient";

  static const String authEmployeeFullUrl = "$loginScreenUrl/$authEmployeeScreenUrl";
  static const String authClientFullUrl = "$loginScreenUrl/$authClientScreenUrl";

  static const String roleRouterScreenUrl = "/";

  // 1. Маршрути верхнього рівня МАЮТЬ починатися зі слеша
  static const String employeeHomeScreenUrl = "/employee";
  static const String serviceTypeScreenUrl = "service-type";
  static const String organizationSuperAdminPanelScreenUrl = "organization-settings";
  static const String personalSuperAdminPanelScreenUrl = "personal-settings";
  static const String clientSuperAdminPanelScreenUrl = "clients-settings";


  static const String clientHomeScreenUrl = "/home";

  // 2. FullUrl тепер — це просто самі константи (так зручніше і менше помилок)
  static const String employeeHomeScreenFullUrl = employeeHomeScreenUrl;
  static const String serviceTypeScreenFullUrl = "$employeeHomeScreenUrl/$serviceTypeScreenUrl";
  static const String organizationSuperAdminPanelScreenFullUrl = "$employeeHomeScreenUrl/$organizationSuperAdminPanelScreenUrl";
  static const String personalSuperAdminPanelScreenFullUrl = "$employeeHomeScreenUrl/$personalSuperAdminPanelScreenUrl";
  static const String clientSuperAdminPanelScreenFullUrl = "$employeeHomeScreenUrl/$clientSuperAdminPanelScreenUrl";




      static const String clientHomeScreenFullUrl = clientHomeScreenUrl;

  static GoRouter createRouter(String initialRoute, {bool isDevMode = false}) {
    return GoRouter(
      initialLocation: initialRoute,
      navigatorKey: navigatorKey,
      routes: [
        GoRoute(
          path: loginScreenUrl,
          builder: (context, state) => const LoginScreen(),
          routes: [
            GoRoute(path: authClientScreenUrl, builder: (context, state) => AuthClientScreen()),
            GoRoute(path: authEmployeeScreenUrl, builder: (context, state) => AuthEmployeeScreen()),
          ],
        ),
        GoRoute(path: roleRouterScreenUrl, builder: (context, state) => const RouterByRoleScreen()),
        GoRoute(
          path: employeeHomeScreenUrl,
          builder: (context, state) => const MainScreenEmployee(),
          routes: [
            GoRoute(path: serviceTypeScreenUrl, builder: (context, state) => const ServiceTypeScreen()),
            GoRoute(path: organizationSuperAdminPanelScreenUrl, builder: (context, state) => const OrganizationSuperAdminPanelScreen()),
            GoRoute(path: personalSuperAdminPanelScreenUrl, builder: (context, state) => const PersonalScreen()),
            GoRoute(path: clientSuperAdminPanelScreenUrl, builder: (context, state) => const ClientsSuperAdminScreen())

          ],
          redirect: (context, state) async {
            if (isDevMode) return null;
            final token = await StorageService().getToken();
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
            final String? token = await StorageService().getToken();
            if (token == null) return loginScreenUrl;

            final decoded = JwtDecoder.decode(token);
            final String scope = decoded['scope'] ?? "";

            if (!scope.contains("CLIENT")) return loginScreenUrl;
            return null;
          },
        ),
      ],
      redirect: (context, state) async {
        if (isDevMode) return null;
        final String? token = await StorageService().getToken();
        final String currentLocation = state.matchedLocation;

        final bool isLoginPage = currentLocation == loginScreenUrl;
        final bool isRegistrationPage = currentLocation == authEmployeeFullUrl || currentLocation == authClientFullUrl;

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
