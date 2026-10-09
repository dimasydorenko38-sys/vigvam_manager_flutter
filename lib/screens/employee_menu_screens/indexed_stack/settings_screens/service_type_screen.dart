import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/organization/service-type_api_service.dart';

class ServiceTypeScreen extends StatefulWidget {
  const ServiceTypeScreen({super.key});

  @override
  State<ServiceTypeScreen> createState() => _ServiceTypeScreenState();
}

class _ServiceTypeScreenState extends State<ServiceTypeScreen> {
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final ServiceTypeApiService _apiServiceType = ServiceTypeApiService();
  bool _isLoading = false;

  List<CardDataModel> serviceTypesCardData = [];

  Future<void> _getAllServiceType() async {
    if (_isLoading) return;
    final dataProvider = context.read<DataProvider>();

    setState(() => _isLoading = true);

    try {
      if (!await dataProvider.loadAllServiceType() && mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження послуг", isError: true);
      }
      serviceTypesCardData = dataProvider.allServiceTypes.map((type) => type.toCardData()).toList();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      log("Error in _getAllServiceType: $e");
      if (mounted) setState(() => serviceTypesCardData = []);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getAllServiceType();
    });
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _createServiceType() async {
    final String serviceType = _serviceTypeController.text.trim();
    final String displayName = _displayNameController.text.trim();

    if (serviceType.isEmpty || displayName.isEmpty) {
      VigVamDialogs.showErrorDialog(context, "Поля не можуть бути порожніми");
      return;
    }
    try {
      final Map<String, dynamic> newServiceData = {"serviceType": serviceType, "displayName": displayName};
      await ServiceTypeApiService().createServiceType(newServiceData);
      VigVamDialogs.showCustomSnackBar(context, "Послугу успішно додано");
      VigVamDialogs.delayScreen();
      _serviceTypeController.clear();
      _displayNameController.clear();
      await _getAllServiceType();
      setState(() {});
    } catch (e) {
      log("Сталася помилка при створенні сервісу: $e");
    }
  }

  Future<void> _updateServiceType(CardDataModel currentCard) async {
    if (currentCard.fields.isEmpty) {
      VigVamDialogs.showErrorDialog(context, "Поля не можуть бути порожніми");
      return;
    }
    try {
      ServiceTypeResponseDto dto = ServiceTypeResponseDto.fromCardData(currentCard);
      await ServiceTypeApiService().updateServiceType(dto.toMap());
      VigVamDialogs.showCustomSnackBar(context, "Послугу ${dto.displayName} змінено");
      await VigVamDialogs.delayScreen();
      await _getAllServiceType();
      setState(() {});
    } catch (e) {
      log("Сталася помилка при зміні сервісу: $e");
      await _getAllServiceType();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: kIsWeb ? const VigVamAppBar(showInWeb: true) : const VigVamAppBar(),
      body: Stack(
        children: [
          VigVamBackgroundBubble(),
          ListView.builder(
            itemCount: serviceTypesCardData.length + 1,
            itemBuilder: (context, index) {
              if (index == serviceTypesCardData.length) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Card(
                      color: theme.colorScheme.secondary,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 15),
                            Text(
                              "Додати нову послугу для ${VigVamConstants.businessName}",
                              style: theme.textTheme.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 30),
                            VigVamInputField(
                              controller: _serviceTypeController,
                              labelText: "Системна назва послуги",
                              prefixIcon: Icon(Icons.computer),
                            ),
                            const SizedBox(height: 15),
                            VigVamInputField(
                              controller: _displayNameController,
                              labelText: "Назва послуги",
                              prefixIcon: Icon(Icons.drive_file_rename_outline),
                            ),
                            const SizedBox(height: 15),
                            ButtonAsLoginVigVam.white(
                              text: "Створити",
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      actionsAlignment: MainAxisAlignment.center,
                                      shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
                                      content: Text(
                                        "Створити нову послугу?\n'${_displayNameController.text}'",
                                        textAlign: TextAlign.center,
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text("Відміна", style: TextStyle(color: Colors.grey)),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _createServiceType();
                                          },
                                          child: const Text("Так, створити"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              final CardDataModel currentCard = serviceTypesCardData[index];
              return DynamicUpdateCard(
                cardDataModel: currentCard,
                viewId: true,
                onPressButton: (updateCard) {
                  _updateServiceType(updateCard);
                },
                customStatusWidget: VigVamInputField.genericSwitch(
                  context: context,
                  initialState: currentCard.isEnabled ?? false,
                  onActivate: () async => await _apiServiceType.enabledServiceType(currentCard.id),
                  onDeactivate: () async => await _apiServiceType.disableServiceType(currentCard.id) ,
                  onComplete: (res) => {
                    if(res) setState(() {})
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
