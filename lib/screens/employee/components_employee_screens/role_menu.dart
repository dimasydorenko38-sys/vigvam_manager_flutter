
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components_of_screens/vigvam_input_field.dart';
import '../../../dto/selectable_item_dto.dart';
import '../../../service/employee_service/access_provider.dart';

class RoleMenu extends StatefulWidget {
  const RoleMenu({super.key});

  @override
  State<RoleMenu> createState() => _RoleMenuState();
}

class _RoleMenuState extends State<RoleMenu> {

  @override
  Widget build(BuildContext context) {
    // 1. Отримуємо доступ до провайдера
    final access = context.watch<AccessProvider>();

    // 2. Готуємо список організацій (мапимо ключі з провайдера в SelectableGenericItem)
    final List<SelectableGenericItem<int>> orgItems = access.currentAuditorsOrgs
        .map((org) => SelectableGenericItem<int>(
      id: org.id,
      title: org.organizationName,
    ))
        .toList();

    // 3. Готуємо список ролей для ОБРАНОЇ організації
    final List<SelectableGenericItem<String>> roleItems = access.currentAuditorsRoles
        .map((role) => SelectableGenericItem<String>(
      id: role,
      title: role,
    ))
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child:
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(width: 20),
            Expanded(
              child: VigVamInputField.getDropdownGeneric<int>(
                placeholder: "Філія",
                icon: Icon(Icons.roofing_sharp),
                resultValue: access.selectedOrgId,
                items: orgItems,
                onChanged: (val) {
                  access.updateContext(val, null);
                },
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: VigVamInputField.getDropdownGeneric<String>(
                placeholder: "Роль",
                icon: Icon(Icons.rocket_launch_rounded),
                resultValue: access.selectedRole,
                items: roleItems,
                onChanged: (role) {
                  access.updateContext(access.selectedOrgId, role);
                },
              ),
            ),
            SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}