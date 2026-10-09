import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/request/employee/create_contract_request_dto.dart';
import 'package:vigvam_manager/dto/request/employee/salary_request_dto.dart';
import 'package:vigvam_manager/dto/request/employee/update_contract_without_salary_request_dto.dart';
import 'package:vigvam_manager/dto/request/employee/update_salary_request_dto.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/screens/components_screens/role_menu.dart';
import 'package:vigvam_manager/service/employee_service/employee/contract_api_service.dart';

import '../../../../components_of_screens/contaiter_list_service_lesson_type.dart';
import '../../../../configurations/enum/role_user_enum.dart';
import '../../../../dto/organization/service-type_response_dto.dart';
import '../../../../service/employee_service/access_provider.dart';
import '../../../../service/employee_service/data_provider.dart';

class CreateContractDialog extends StatefulWidget {
  final ContractEmployeeResponseDto? contract;
  final int? employeeId;

  const CreateContractDialog({super.key, this.contract, this.employeeId});

  @override
  State<CreateContractDialog> createState() => _CreateContractDialogState();
}

class _CreateContractDialogState extends State<CreateContractDialog> {
  CardDataModel? contractModel;
  CardDataModel? modelCreate;
  List<ServiceTypeResponseDto> selectedServiceList = [];
  Map<ServiceTypeResponseDto, List<String>> selectedTypes = {};
  Map<String, ServiceLessonTypeControllers> controllers = {};
  TextEditingController activatedDateController = TextEditingController();
  final ContractApiService _contractApiService = ContractApiService();


  ServiceLessonTypeControllers getControllers(int serviceId, String lessonType) {
    final key = "${serviceId}_$lessonType";
    return controllers.putIfAbsent(key, () => ServiceLessonTypeControllers());
  }

  @override
  void dispose() {
    // Важливо: очищаємо пам'ять!
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.contract != null) {
      contractModel = widget.contract!.toCardModel(context);
      context.read<DataProvider>().loadAllServiceType();
      context.read<AccessProvider>().loadLessonTypes();
      if(widget.contract!.id == 0){
        modelCreate = widget.contract!.toCardModelToCreate(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Редагування контракту", style: Theme.of(context).textTheme.bodyMedium)),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            if (contractModel != null)
              if(contractModel!.id !=0) _buildContractCard(context, widget.contract!),
              if(contractModel!.id == 0)
                DynamicUpdateCard(cardDataModel: modelCreate! , onPressButton: (model){}, viewButton: false,),
            VigVamServiceListUI(
              serviceTypesMap: selectedTypes,
              runSetState: () => setState(() {}),
              widgetBuilder: (service, lesson) {
                return Column(children: [_buildSalaryContainer(service, lesson, controllers), const SizedBox(height: 10)]);
              },
            ),
            const SizedBox(height: 20),
            const Divider(),
            Padding(
              padding: VigVamConstants.defaultPaddingScreen,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: VigVamInputField.getDatePickerField(
                      context,
                      activatedDateController,
                      "Дата активації",
                      initialDate: DateTime.now(),
                    ),
                  ),
                  if (widget.contract?.id != 0 && widget.contract?.id != null)
                    VigVamReloadButton(
                      title: "Додати ЗП",
                      icon: Icons.monetization_on_outlined,
                      onPressed: () {
                        _updateSalary(controllers, widget.contract, activatedDateController);
                        setState(() {});
                      },
                    ),
                  if (widget.contract?.id == null || widget.contract?.id == 0)
                    VigVamReloadButton(
                      title: "Створити",
                      icon: Icons.monetization_on_outlined,
                      onPressed: () {
                        _createContract(controllers, modelCreate!, activatedDateController);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 200),
          ],
        ),
      ),
    );
  }

  Card _buildContractCard(BuildContext context, ContractEmployeeResponseDto currentContract) {
    final DataProvider dataProvider = context.read<DataProvider>();

    var allEmployees = dataProvider.allEmployeeEntityByOrgMap.values.expand((list) => list).toList();
    List<SelectableGenericItem> dropEmployeeList = allEmployees.map((e) => SelectableGenericItem.fromEmployeeEntity(e)).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          spacing: 12,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("ID: ${currentContract.id}", style: Theme.of(context).textTheme.displaySmall,)
              ],
            ),
              VigVamInputField.getStaticViewField(
                context: context,
                label: FieldMetadata.lookup("role").label,
                value: FieldMetadata.roleUserTranslations[currentContract.role.name] ?? currentContract.role.name,
                fieldIcon: FieldMetadata.lookup("role").icon,
              ),
            VigVamInputField.getDropdownGeneric(
              context: context,
              placeholder: FieldMetadata.lookup("masterEmployee").label,
              icon: Icon(FieldMetadata.lookup("masterEmployee").icon),
              startValue: currentContract.masterEmployee,
              items: dropEmployeeList,
              onChanged: (newId) {
                currentContract.masterEmployee = newId;
              },
            ),
            if(currentContract.id != 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Switch(
                    value: currentContract.status == Status.ENABLED,
                    onChanged: (bool value) {
                      setState(() {
                        if (value) {
                          currentContract.status = Status.ENABLED;
                        } else {
                          currentContract.status = Status.DISABLED;
                        }
                      });
                    },
                  ),
                  ButtonSaveVigVam(
                    onPressed: () {
                      setState(() {
                        _updateContract(
                          new UpdateContractWithOutSalaryRequestDto(
                            id: currentContract.id,
                            role: currentContract.role.name,
                            masterEmployee: currentContract.masterEmployee,
                            status: currentContract.status,
                          ),
                        );
                      });
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _updateContract(UpdateContractWithOutSalaryRequestDto dto) async {
    bool res = await _contractApiService.updateContractWithOutSalary(dto);
    if (!res) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось оновити контракт", isError: true);
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Дані оновлено");
    }
  }

  Widget _buildSalaryContainer(
    ServiceTypeResponseDto service,
    String lesson,
    Map<String, ServiceLessonTypeControllers> controllers,
  ) {
    final key = "${service.id}_$lesson";
    final groupControllers = getControllers(service.id, lesson);

    return Center(
      child: Column(
        spacing: 5,
        children: [
          Row(
            spacing: 4,
            children: [
              Expanded(
                // Тепер тут можна сміливо використовувати Expanded
                child: VigVamInputField(
                  controller: groupControllers.value,
                  labelText: "Ставка",
                  keyboardType: TextInputType.number,
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                ),
              ),
              Expanded(
                // Тепер тут можна сміливо використовувати Expanded
                child: VigVamInputField(
                  controller: groupControllers.premium,
                  labelText: "Премія",
                  keyboardType: TextInputType.number,
                  prefixIcon: Icon(Icons.monetization_on),
                ),
              ),
            ],
          ),
          VigVamInputField(
            controller: groupControllers.weekend,
            labelText: "Доплата за вихідний",
            keyboardType: TextInputType.number,
            prefixIcon: Icon(Icons.weekend_outlined),
          ),
        ],
      ),
    );
  }

  void _updateSalary(
    Map<String, ServiceLessonTypeControllers> controllers,
    ContractEmployeeResponseDto? contract,
    TextEditingController dateController,
  ) async {
    String activatedDate = VigVamRefactor.formatDateForBackend(dateController.text);

    List<SalaryRequestDto> salaryList = [];

    _createSalaryList(controllers, salaryList, dateController);

    final UpdateSalaryRequestDto requestDto = UpdateSalaryRequestDto(
      contractId: contract!.id,
      activatedDate: activatedDate,
      salary: salaryList,
    );

    if (await ContractApiService().updateSalaryByContract(requestDto)) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "ЗП успішно додано");
      if (mounted) Navigator.of(context).pop(true);
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалося виконати", isError: true);
    }
  }

  void _createContract(
    Map<String, ServiceLessonTypeControllers> controllers,
    CardDataModel contractModel,
    TextEditingController dateController,
  ) async {
    List<SalaryRequestDto> salaryList = [];
    String activatedDate = VigVamRefactor.formatDateForBackend(dateController.text);

    _createSalaryList(controllers, salaryList, dateController);

    final CreateContractRequestDto requestDto = CreateContractRequestDto(
      activatedDate: DateTime.parse(activatedDate),
      employeeId: widget.employeeId!,
      organizationId: (contractModel.fields.firstWhere((f) => f.key == "organization").value),
      role: (contractModel.fields.firstWhere((f) => f.key == "role").value as RoleUser).name,
      salary: salaryList,
    );

    log("роль: ${requestDto.role}");

    if (await ContractApiService().createContract(requestDto)) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Посаду створено");
      if (mounted) Navigator.of(context).pop(true);
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалося виконати", isError: true);
    }
  }

  void _createSalaryList(
    Map<String, ServiceLessonTypeControllers> controllers,
    List<SalaryRequestDto> salaryList,
    TextEditingController dateController,
  ) {
    if (dateController.text.isEmpty) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Вкажіть дату активації", isError: true);
    }
    if (controllers.isEmpty) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Додайте послугу", isError: true);
    }

    controllers.forEach((key, controller) {
      final parts = key.split('_');
      final serviceId = int.parse(parts[0]);
      final lessonType = parts[1];
      final fields = controller;

      if (fields.value.text.isEmpty) {
        if (mounted) VigVamDialogs.showCustomSnackBar(context, "Вкажіть ставку ЗП", isError: true);
        return;
      }

      salaryList.add(
        SalaryRequestDto(
          serviceTypeId: serviceId,
          lessonType: lessonType,
          value: int.parse(fields.value.text),
          premiumValue: int.tryParse(fields.premium.text),
          weekendValue: int.tryParse(fields.weekend.text),
        ),
      );
    });
  }
}

class ServiceLessonTypeControllers {
  final TextEditingController value = TextEditingController();
  final TextEditingController premium = TextEditingController();
  final TextEditingController weekend = TextEditingController();

  void dispose() {
    value.dispose();
    premium.dispose();
    weekend.dispose();
  }
}
