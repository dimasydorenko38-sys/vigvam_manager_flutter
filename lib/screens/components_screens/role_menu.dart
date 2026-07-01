import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components_of_screens/vigvam_input_field.dart';
import '../../dto/selectable_item_dto.dart';
import '../../service/employee_service/access_provider.dart';

class RoleMenu extends StatefulWidget {
  final bool isVisible;
  static const double roleMenuHeight = 40.0;

  const RoleMenu({super.key, this.isVisible = true});

  @override
  State<RoleMenu> createState() => _RoleMenuState();
}



class _RoleMenuState extends State<RoleMenu> {
  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessProvider>();

    if (!widget.isVisible && !View.of(context).viewInsets.bottom.isFinite) {
    }

    final List<SelectableGenericItem<int>> orgSelectableItems = access.currentAuditorOrgList
        .map((org) => SelectableGenericItem<int>.fromOrganizationResponseDto(org))
        .toList();

    final List<SelectableGenericItem<String>> roleSelectableItems = access.currentAuditorRoles
        .map((role) => SelectableGenericItem<String>.fromRoleUserResponseDto(role))
        .toList();

    return Container(
      height: RoleMenu.roleMenuHeight,
      color: Colors.transparent,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const SizedBox(width: 20),
              Expanded(
                child: VigVamInputField.getDropdownGeneric<int>(
                  context: context,
                  placeholder: "Філія",
                  icon: const Icon(Icons.roofing_sharp),
                  startValue: access.selectedOrgId,
                  items: orgSelectableItems,
                  onChanged: (orgId) => {
                    access.setOrganization(orgId),
                    setState(() {})
                    },
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: VigVamInputField.getDropdownGeneric<String>(
                  context: context,
                  placeholder: "Роль",
                  icon: const Icon(Icons.rocket_launch_rounded),
                  startValue: access.selectedRole?.apiName,
                  items: roleSelectableItems,
                  onChanged: (roleKey) {
                    access.updateContext(
                        access.selectedOrgId,
                        access.currentAuditorRoles.firstWhere((r) => r.apiName == roleKey)
                    );
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
        ),
      ),
    );
  }
}
