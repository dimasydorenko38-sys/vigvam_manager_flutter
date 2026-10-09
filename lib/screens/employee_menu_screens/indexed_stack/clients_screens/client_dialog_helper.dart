
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/service/employee_service/client_services/client_api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class ClientDialogHelper {
  static Future<void> showClientDetails(BuildContext context, int? clientId) async {
    final ClientApiService clientApiService = ClientApiService();
    if (clientId == null) {
      VigVamDialogs.showCustomSnackBar(context, "Помилка: ID клієнта відсутній", isError: true);
      return;
    }

    DataProvider dataProvider = context.read<DataProvider>();
    ClientEntity? client;

    if (dataProvider.accessProvider.isDevProcess) {
      client = MockData().clientsEntities.firstWhere((c) => c.id == clientId, orElse: () => MockData().clientsEntities.first);
    } else {
      client = await clientApiService.getById(clientId);
    }

    if (client == null) {
      if (context.mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Не вдалося завантажити профіль клієнта", isError: true);
      }
      return;
    }

    CardDataModel cardViewClient = client.toInfoContainerCardDataModel(context);
    CardDataModel cardUpdateClient = client.toUpdateCardDataModel(context);

    Widget data = Column(
      spacing: 10,
      children: [
        DynamicUpdateCard(
          cardDataModel: cardUpdateClient,
          onPressButton: (c) {
            //todo PostMethod - update
          },
          customStatusWidget: VigVamInputField.genericSwitch(
            context: context,
            initialState: client.status == Status.ENABLED,
            onActivate: () => clientApiService.enableClient(client!.id),
            onDeactivate: () => clientApiService.disableClient(client!.id),
            onComplete: (success) => {
              if (success)
                {if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Статус ${client!.name} змінено успішно")}
              else
                {if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true)},
            },
          ),
          viewId: true,
        ),
        InfoDialog.buildStyleContainer(
          context,
          cardViewClient.fields.map((c) => InfoDialog.buildStyledRow(context, c.key, c.value.toString())).toList(),
        ),
        // Тут твої віджети для відображення даних клієнта
      ],
    );

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => InfoDialog(widget: Center(child: data)),
      );
    }
  }
}
