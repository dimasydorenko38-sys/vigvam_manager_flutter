import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/headlines_vigvam.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';

class HomeEmployeeScreen extends StatelessWidget {
  const HomeEmployeeScreen({super.key});

  Widget _buildDataRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 5),
        Text(value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AccessProvider accessProvider = context.watch<AccessProvider>();
    final organizations = accessProvider.currentAuditorOrgList;
    final userRolesNames = accessProvider.userAccess.values
        .expand((roles) => roles)
        .map((role) => role.displayName)
        .toSet()
        .toList();

    return Material(
      color: Colors.transparent,
      child: SingleChildScrollView( // Скрол тепер обгортає ВСЕ
        physics: const BouncingScrollPhysics(), // Приємний скрол як в iOS
        child: Center(
          child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: VigVamConstants.myBorderRadius,
                    side: BorderSide(
                      color: Colors.black.withOpacity(0.1),
                      width: 1.0,
                    ),
                  ),
                  elevation: 15, // Легка тінь, щоб не було "брудного" ефекту
                  color: VigVamColors.backgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min, // Важливо для Column всередині скрола
                      children: [
                        const Center(
                          child: VigVamHeadlines(text: "Вітаю !!!\nВаші дані:"),
                        ),
                        const SizedBox(height: 25),

                        // Основні дані
                        _buildDataRow("Логін:", accessProvider.userData.login),
                        const SizedBox(height: 12),
                        _buildDataRow("Прізвище:", accessProvider.userData.lastName),
                        const SizedBox(height: 12),
                        _buildDataRow("Імʼя:", accessProvider.userData.name),

                        const SizedBox(height: 35),
                        const VigVamHeadlines(text: "Ваші організації:"),
                        const SizedBox(height: 10),

                        if (organizations.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              "Ваш керівник ще не призначив жодного контракту для Вас.",
                              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          )
                        else
                          ...organizations.map(
                                (org) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.business, size: 18, color: VigVamColors.primaryThemeColor),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(org.organizationName, overflow: TextOverflow.ellipsis)),
                                  Text(' (${org.organizationCity})', style: const TextStyle(color: Colors.grey)),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 35),
                        const VigVamHeadlines(text: "Ваші Ролі:"),
                        const SizedBox(height: 10),

                        ...userRolesNames.map(
                              (role) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              children: [
                                const Icon(Icons.rocket_launch_rounded, size: 18, color: VigVamColors.primaryThemeColor),
                                const SizedBox(width: 10),
                                Text(role, style: const TextStyle(fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
                // Додатковий відступ знизу, щоб остання роль не впиралася в край екрана
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
