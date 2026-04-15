import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/dto/organization_response_dto.dart';
import 'package:vigvam_manager/service/api/storage_service.dart';

import '../../dto/selectable_item_dto.dart';
import 'components_employee_screens/role_menu.dart';

void main() {
  runApp(const HomeScreenEmployee());
}

class HomeScreenEmployee extends StatelessWidget {
  const HomeScreenEmployee({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: VigVamAppBar(showBubble: false),
      body: Column(
        children: [
          RoleMenu(),
        ],
      ),
    );
  }
}

