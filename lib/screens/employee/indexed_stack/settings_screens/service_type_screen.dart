import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/headlines_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/organization/service-type_api_service.dart';

class ServiceTypeScreen extends StatefulWidget {
  const ServiceTypeScreen({super.key});

  @override
  State<ServiceTypeScreen> createState() => _ServiceTypeScreenState();
}

class _ServiceTypeScreenState extends State<ServiceTypeScreen> {
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();

  List<CardDataModel> serviceTypes = [];

  Future<void> getAllServiceType() async {
    if(context.read<AccessProvider>().isDevProcess){
      serviceTypes = context.read<AccessProvider>().serviceTypes.map((dto) => dto.toCardData()).toList();
      return;
    };
      try {
        List<ServiceTypeResponseDto> dtoList = await ServiceTypeApiService().getAllServiceType();
        if (mounted) {
          setState(() {
            serviceTypes = dtoList.map((dto) => dto.toCardData()).toList();
          });
        }
      } catch (e) {
        log("Error: $e");
        if (mounted) {
          setState(() {
            serviceTypes = [];
          });
        }
    }
  }

  @override
  void initState() {
    super.initState();
      setState(() {
        getAllServiceType();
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
      await getAllServiceType();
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
      VigVamDialogs.delayScreen();
      await getAllServiceType();
      setState(() {});
    }catch(e){
      log("Сталася помилка при зміні сервісу: $e");
      await getAllServiceType();
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: kIsWeb ? const VigVamAppBar(showInWeb: true) : const VigVamAppBar(),
      body: Stack(
        children: [
          VigVamBackgroundBubble(),
          ListView.builder(
            padding: const EdgeInsets.only(top: 100, left: 10, right: 10, bottom: 60),
            itemCount: serviceTypes!.length + 1,
            itemBuilder: (context, index) {
              if (index == serviceTypes!.length) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 60, horizontal: 10),
                      elevation: 30,
                      shape: RoundedRectangleBorder(
                        borderRadius: VigVamConstants.myBorderRadius,
                        side: const BorderSide(color: Colors.black12),
                      ),
                      color: VigVamColors.accentColorOrange,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 15),
                            const VigVamHeadlines(text: "Додати нову послугу для ${VigVamConstants.businessName}", fontSize: 18),
                            const SizedBox(height: 30),
                            VigVamInputField(
                              controller: _serviceTypeController,
                              labelText: "serviceType",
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
                                // Спочатку прибираємо клавіатуру
                                FocusScope.of(context).unfocus();

                                // Викликаємо вікно підтвердження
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

              final CardDataModel currentCard = serviceTypes[index];
              return DynamicUpdateCard(cardDataModel: currentCard, onPressButton: (updateCard){
                _updateServiceType(updateCard);
              });

              // return DynamicUpdateCard(
              //   data: serviceTypes![index],
              //   showStatus: true,
              //   onPressButton: (updatedMap) {
              //     _updateServiceType(updatedMap);
              //     log("Оновлено $index: $updatedMap");
              //   },
              // );
            },
          ),
        ],
      ),
    );
  }
}
