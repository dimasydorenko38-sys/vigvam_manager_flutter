import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/generic_option_picker.dart';
import 'package:vigvam_manager/components_of_screens/info_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/request/update_contract_without_salary_request_dto.dart';
import 'package:vigvam_manager/dto/request/update_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/contract_api_service.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class AllEmployeeContractsListScreen extends StatefulWidget {
  final int employeeId;

  const AllEmployeeContractsListScreen({super.key, required this.employeeId});

  @override
  State<AllEmployeeContractsListScreen> createState() => _AllEmployeeContractsListScreenState();
}

class _AllEmployeeContractsListScreenState extends State<AllEmployeeContractsListScreen> {
  final EmployeeApiService _employeeApiService = EmployeeApiService();
  final ContractApiService _contractApiService = ContractApiService();

  EmployeeEntity? employeeEntity;

  List<ContractEmployeeResponseDto> contractList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployeeData(context, widget.employeeId);
      _contractListLoad(context, widget.employeeId);
      _getServices(context);
    });
  }

  Future<void> _loadEmployeeData(BuildContext context, int employeeId) async {
    if (employeeEntity != null) return;
    AccessProvider accessProvider = context.read<AccessProvider>();
    if (accessProvider.isDevProcess) {
      setState(() {
        employeeEntity = MockData().employeeEntity;
      });
      return;
    }
    EmployeeEntity? entity = await _employeeApiService.getEmployeeEntity(context, employeeId, accessProvider.selectedOrgId);
    if (!mounted) return;

    setState(() {
      employeeEntity = entity;
      log("Завантажено дані працівника");
    });
  }

  void _contractListLoad(BuildContext context, int employeeId) async {
    if (contractList.isNotEmpty) return;
    AccessProvider accessProvider = context.read<AccessProvider>();
    int? selectedOrg = accessProvider.selectedOrgId;
    if (selectedOrg == null) return;
    if (accessProvider.isDevProcess) {
      contractList.add(MockData().contract);
      return;
    }
    contractList = await _contractApiService.getActiveContractsByOrgId(employeeId, selectedOrg, Status.ENABLED);
    setState(() {});
  }

  Future<void> _getServices(BuildContext context) async {
    bool isLoadService = await context.read<DataProvider>().loadActiveServiceType();
    if (!isLoadService) {
      if (mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження послуг (активних)");
      }
    }

    // final services = await dataProvider.loadActiveServiceType();
    // if (mounted) {
    //   setState(() {
    //     // 3. Оновлюємо локальну змінну і викликаємо перемалювання
    //     _services = services;
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    final AccessProvider accessProvider = context.watch<AccessProvider>();
    final DataProvider dataProvider = context.read<DataProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: VigVamAppBar(showBubble: true),
      body: Stack(
        children: [
          const VigVamBackgroundBubble(),
          const VigVamBackgroundBubble(bottom: -1070, right: 200, speedFactor: 2),

          ListView.builder(
            itemCount: contractList.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildEmployeeCard(accessProvider, context);
              }
              ContractEmployeeResponseDto currentContract = contractList[index - 1];
              CardDataModel model = currentContract.toCardModel(context);
              return Padding(
                padding: const EdgeInsets.all(14.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.all(Radius.circular(44)),
                  ),
                  child: Column(
                    children: [
                      DynamicUpdateCard(
                        cardDataModel: model,
                        onPressButton: (model) {
                          _updateContract(model);
                        },
                        viewId: true,
                        viewInfo: true,
                        onPressInfo: () => _buildInfoDialog(currentContract.toCardModelForInfo()),
                      ),
                      VigVamReloadButton(
                        title: "Додати ЗП",
                        icon: Icons.add_circle_outline,
                        onPressed: () => {
                          //TODO
                          _createOrUpdateContract(currentContract, employeeEntity?.id),
                        },
                      ),
                      _buildSalaryTable(currentContract.salary),
                      // SalaryDataTable(salaries: currentContract.salary, dataProvider: dataProvider),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(AccessProvider accessProvider, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20),
      child: Column(
        children: [
          Text("Адмін Панель"),
          _employeeInfoCard(employeeEntity),
          const Divider(),
          SizedBox(height: 20),
          Text(
            'Посади по філії "${accessProvider.organizationNameList.firstWhere((org) => org.id == accessProvider.selectedOrgId).organizationName}"',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          VigVamReloadButton(
            title: "Додати посаду",
            icon: Icons.add_circle_outline,
            onPressed: () {
              //TODO
            },
          ),
        ],
      ),
    );
  }

  Widget _employeeInfoCard(EmployeeEntity? employeeEntity) {
    if (employeeEntity == null) {
      return Text("Дані Спеціаліста порожні");
    } else {
      CardDataModel cardDataModel = employeeEntity.toCardDataModelForUpdate();
      return DynamicUpdateCard(
        cardDataModel: cardDataModel,
        onPressButton: (model) {
          _updateEmployee(model);
        },
        buttonText: "Редагувати",
        buttonIcon: Icons.cloud_upload,
      );
    }
  }

  void _updateEmployee(CardDataModel modelEmployee) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsAlignment: MainAxisAlignment.center,
          alignment: Alignment.center,
          title: const Text("Підтвердження"),
          content: const Text("Ви впевнені, що хочете оновити дані спеціаліста?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Повертає false
              child: Text("Скасувати", style: Theme.of(context).textTheme.bodySmall),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true), // Повертає true
              child: const Text("Оновити"),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    UpdateEmployeeResponseDto dto = UpdateEmployeeResponseDto.fromCardDataModel(modelEmployee);
    bool res = await _employeeApiService.updateEmployee(dto);

    if (res) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Дані спеціаліста оновлено");
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка, дані не оновлено", isError: true);
    }

    if (mounted) setState(() {});
  }

  void _buildInfoDialog(CardDataModel model) {
    Widget data = InfoDialog.buildStyleContainer(
      context,
      model.fields.map((f) {
        // 1. Перетворюємо будь-який тип даних на рядок
        String valueString;
        if (f.value is DateTime) {
          valueString = f.value.toString().split(' ')[0]; // Або використовуйте DateFormat
        } else {
          valueString = f.value.toString();
        }
        // 2. Передаємо вже рядок
        return InfoDialog.buildStyledRow(context, f.key.toString(), valueString);
      }).toList(),
    );

    showDialog(
      context: context,
      builder: (context) => InfoDialog(widget: data),
    );
  }

  Widget _buildSalaryTable(List<SalaryResponseDto> salaries) {
    final services = context.watch<DataProvider>().activeServiceTypes;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 10,
        columns: [
          const DataColumn(label: Text("ID")),
          const DataColumn(label: Text("Послуга")),
          const DataColumn(label: Text("Тип")),
          DataColumn(label: const Text("Сума")),
          DataColumn(label: const Text("Премія")),
          const DataColumn(label: Text("")),
        ],
        rows: salaries.map((salary) {
          final name = services.firstWhereOrNull((s) => s.id == salary.serviceType)?.displayName ?? "—";
          return DataRow(
            cells: [
              DataCell(Text("${salary.id}")),
              DataCell(Text(name)),
              DataCell(Text("${FieldMetadata.lessonTypeTranslations[salary.lessonType]}")),
              DataCell(Text("${salary.value}")),
              DataCell(Text("${salary.premiumValue}")),
              DataCell(
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.info_outline), onPressed: () => _buildSalaryInfo(salary)),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _buildSalaryInfo(SalaryResponseDto salary) {
    CardDataModel model = salary.toCardDataModelForInfo(context.read<DataProvider>());
    Widget data = InfoDialog.buildStyleContainer(
      context,
      model.fields.map((f) => InfoDialog.buildStyledRow(context, f.key, f.value)).toList(),
    );

    showDialog(
      context: context,
      builder: (context) => InfoDialog(widget: data),
    );
  }

  void _updateContract(CardDataModel model) async {
    UpdateContractWithOutSalaryRequestDto dto = UpdateContractWithOutSalaryRequestDto.fromCardModel(model);
    bool res = await _contractApiService.updateContractWithOutSalary(dto);
    if (!res) {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось оновити контракт", isError: true);
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Дані оновлено");
      setState(() {});
    }
  }

  Future<void> _createOrUpdateContract(ContractEmployeeResponseDto? currentContract, int? employeeId) async {
    // Відкриваємо діалог і чекаємо на результат
    final result = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      builder: (context) => CreateContractDialog(contract: currentContract, employeeId: employeeId),
    );

    // Перевіряємо, чи повернув діалог результат (наприклад, true, якщо успішно оновлено)
    if (result == true && mounted) {
      VigVamDialogs.showCustomSnackBar(context, "Контракт успішно збережено!");
      // Тут можна викликати оновлення списку, якщо потрібно
      // _loadCurrentEmployeeNames(...);
    }
  }
}

class CreateContractDialog extends StatefulWidget {
  final ContractEmployeeResponseDto? contract;
  final int? employeeId;

  const CreateContractDialog({super.key, this.contract, this.employeeId});

  @override
  State<CreateContractDialog> createState() => _CreateContractDialogState();
}

class _CreateContractDialogState extends State<CreateContractDialog> {
  CardDataModel? contractModel;
  List<ServiceTypeResponseDto> selectedServiceList = [];

  @override
  void initState() {
    super.initState();
    if (widget.contract != null) {
      contractModel = widget.contract!.toCardModel(context);
      context.read<DataProvider>().loadAllServiceType();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final DataProvider dataProvider = context.read<DataProvider>();
    return Scaffold(
      appBar: AppBar(title: Text("Редагування контракту")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (contractModel != null) DynamicUpdateCard(cardDataModel: contractModel!, onPressButton: (model) {}),
            _buildServiceTypeHeader(theme, context, dataProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceTypeHeader(ThemeData theme, BuildContext context, DataProvider dataProvider) {
    return Padding(
            padding: VigVamConstants.defaultPaddingScreen,
            child: Expanded(
              child: Row(
                children: [
                  Text("Додати послугу", style: theme.textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      // Виклик методу відбувається при натисканні, а не при побудові дерева віджетів
                      VigVamOptionPicker.showGeneric(
                        context: context,
                        title: "Додати послугу",
                        allItems: dataProvider.activeServiceTypes,
                        alreadySelectedItems: selectedServiceList,
                        getTextLabelOfGenericType: (type) => type.displayName,
                        onItemSelected: (type) {
                          setState(() {
                            // setState потрібен для оновлення UI
                            selectedServiceList.add(type);
                          });
                        },
                      );
                    },
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(
                      // Використовуємо secondary для акцентної кнопки
                      backgroundColor: theme.colorScheme.secondary,
                      foregroundColor: theme.colorScheme.onSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
