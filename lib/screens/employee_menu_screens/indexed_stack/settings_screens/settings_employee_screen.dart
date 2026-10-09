import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class SettingsEmployeeScreen extends StatelessWidget {
  const SettingsEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accessProvider = context.watch<AccessProvider>();

    return VigVamIndexStackPage(
      child: Padding(
        padding: VigVamConstants.defaultPaddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSuperAdminPanel(context),

            _buildAdminPanel(context),

            const SizedBox(height: 30),
            VigVamReloadButton(onPressed: context.read<DataProvider>().clear),
            ButtonAsLoginVigVam(
              width: 300,
              text: "Вийти",
              onPressed: () async {
                await StorageService().clearAuth();
                if (context.mounted) context.go(AppRouter.loginScreenUrl);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuperAdminPanel(BuildContext context) {
    AccessProvider accessProvider = context.read<AccessProvider>();
    if (accessProvider.selectedRole?.apiName != RoleUser.SUPER_ADMIN.name) {
      return const SizedBox.shrink(); // Повертаємо порожній віджет, якщо роль не відповідає
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10), // Додано відступ для зручності
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          spacing: 10,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Картка засновника".toUpperCase(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[700]),
            ),

            ButtonAsLoginVigVam.white(
              width: double.infinity,
              text: "Послуги мережі",
              onPressed: () => context.push(AppRouter.serviceTypeScreenFullUrl),
            ),

            ButtonAsLoginVigVam.white(
              width: double.infinity,
              text: "Організації мережі",
              onPressed: () => context.push(AppRouter.organizationSuperAdminPanelScreenFullUrl),
            ),

            ButtonAsLoginVigVam.white(
              width: double.infinity,
              text: "Персонал мережі",
              onPressed: () {
                context.push(AppRouter.personalSuperAdminPanelScreenFullUrl);
              },
            ),
            ButtonAsLoginVigVam.white(
              width: double.infinity,
              text: "Клієнти мережі",
              onPressed: () {
                context.push(AppRouter.clientSuperAdminPanelScreenFullUrl);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminPanel(BuildContext context) {
    AccessProvider accessProvider = context.read<AccessProvider>();
    final allowedRoles = [RoleUser.SUPER_ADMIN.name, RoleUser.ADMIN.name];
    final currentRole = accessProvider.selectedRole?.apiName;

    if (!allowedRoles.contains(currentRole)) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          // Якщо ваш Flutter підтримує параметр spacing, залиште його:
          spacing: 10,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Адмін панель".toUpperCase(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[700]),
            ),
            ButtonAsLoginVigVam.white(
              width: double.infinity,
              text: "---",
              onPressed: () {
                // Логіка для адмін панелі
              },
            ),
          ],
        ),
      ),
    );
  }
}
