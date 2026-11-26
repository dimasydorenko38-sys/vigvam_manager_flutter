import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/client_dialog_helper.dart';
import 'package:vigvam_manager/service/employee_service/client_services/child_api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class ChildDialogHelper {
  static Future<void> showChildDetails(
      BuildContext context,
      int? id,
      ) async {
    final ChildApiService childApiService = ChildApiService();
    if (id == null) {
      VigVamDialogs.showCustomSnackBar(context, "Помилка: ID дитини відсутній", isError: true);
      return;
    }

    DataProvider dataProvider = context.read<DataProvider>();
    ChildEntity? child;

    if (dataProvider.accessProvider.isDevProcess) {
      child = MockData().child;
    } else {
      child = await childApiService.getById(id);
      if (!context.mounted) return;
    }

    if (child == null) {
      if (context.mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Не вдалося завантажити профіль дитини", isError: true);
      }
      return;
    }

    CardDataModel childModel = child.toUpdateCardModel();

    if (!context.mounted) return;

    Widget data = Column(
      spacing: 10,
      children: [
        DynamicUpdateCard(
          cardDataModel: childModel,
          onPressButton: (model) async {
            bool success = await childApiService.update(child!.fromUpdateCardModel(child, model));
            if (success) {
              if (context.mounted) {
                Navigator.of(context).pop();
                VigVamDialogs.showCustomSnackBar(context, "Дані оновлено успішно");
              }
            } else {
              if (context.mounted) {
                Navigator.of(context).pop();
                VigVamDialogs.showCustomSnackBar(context, "Помилка оновлення даних", isError: true);
              }
            }
          },
          viewId: true,
          customStatusWidget: VigVamInputField.genericSwitch(
            context: context,
            initialState: child.status == Status.ENABLED,
            onActivate: () => childApiService.enableChild(id),
            onDeactivate: () => childApiService.disableChild(id),
            onComplete: (success) => {
              if (!success)
                {VigVamDialogs.showCustomSnackBar(context, "Виникла помилка\nспробуйте ще раз", isError: true)}
              else
                {VigVamDialogs.showCustomSnackBar(context, "Статус для ${child!.lastName} ${child.name} успішно змінено")},
            },
          ),
        ),
        _buildChildData(context, child),
        const SizedBox(height: 20),
        // const Text("Дані про батьків:"),
        // _buildClientData(context, child.client),
        ButtonSaveVigVam(
          onPressed: () {
            Navigator.of(context).pop();
            ClientDialogHelper.showClientDetails(context, child!.clientId);
          },
          text: "До профілю батьків",
          icon: Icons.family_restroom,
        ),
      ],
    );

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => InfoDialog(widget: Center(child: data)),
      );
    }
  }

  static Widget _buildChildData(BuildContext context, ChildEntity child) {
    List<Widget> styledRowList = [const Text("дані відсутні")];
    styledRowList = child.toInfoCardDataModel().fields.map((f) => InfoDialog.buildStyledRow(context, f.key, f.value)).toList();
    return InfoDialog.buildStyleContainer(context, styledRowList);
  }

// static Widget _buildClientData(BuildContext context, ClientEntity client) {
//   List<Widget> styledRowList = [const Text("дані відсутні")];
//   styledRowList = client
//       .toViewCardDataModel(context)
//       .fields
//       .map((f) => InfoDialog.buildStyledRow(context, f.key, f.value))
//       .toList();
//   return InfoDialog.buildStyleContainer(context, styledRowList);
// }
}
