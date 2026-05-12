import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/configurations/app_router.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enam/role_user_enam.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';

class SettingsEmployeeScreen extends StatelessWidget {
  const SettingsEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accessProvider = context.watch<AccessProvider>();

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0), // Відступи зверху/знизу
          child: Center(
            // Це забезпечить центрування по горизонталі
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (accessProvider.selectedRole?.apiName == RoleUser.SUPER_ADMIN.name) ...[
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: VigVamConstants.myBorderRadius,
                      side: BorderSide(color: Colors.black.withOpacity(0.1)),
                    ),
                    elevation: 15,
                    color: VigVamColors.backgroundColor,
                    child: SizedBox(
                      width: 350,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Режим засновника".toUpperCase(), // Додав капс для стилю
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[700]),
                            ),
                            const SizedBox(height: 20),
                            ButtonAsLoginVigVam.white(
                              width: double.infinity, // Кнопка підлаштується під ширину картки
                              text: "Послуги мережі",
                              onPressed: () {
                                context.push(AppRouter.serviceTypeScreenFullUrl);
                              },
                            ),
                            const SizedBox(height: 10),
                            ButtonAsLoginVigVam.white(
                              width: double.infinity, // Кнопка підлаштується під ширину картки
                              text: "Організації",
                              onPressed: () {
                                context.push(AppRouter.organizationSuperAdminPanelScreenFullUrl);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 30),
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
        ),
      ),
    );
  }
}
