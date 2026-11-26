import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/request/employee/update_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/contract_employee_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/contract_api_service.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';
import 'create_update_contract_screen.dart';

class ActiveContractListScreen extends StatefulWidget {
  final int employeeId;
  final bool allContract;

  const ActiveContractListScreen({super.key, required this.employeeId, this.allContract = false});

  @override
  State<ActiveContractListScreen> createState() => _ActiveContractListScreenState();
}

class _ActiveContractListScreenState extends State<ActiveContractListScreen> {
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

  void _contractListLoad(BuildContext context, int employeeId, {bool forceUpdate = false}) async {
    if (contractList.isNotEmpty && !forceUpdate) return;
    AccessProvider accessProvider = context.read<AccessProvider>();
    int? selectedOrg = accessProvider.selectedOrgId;
    if (selectedOrg == null) return;
    if (accessProvider.isDevProcess) {
      contractList.add(MockData().contract);
      return;
    }
    if(widget.allContract){
      contractList = await _contractApiService.getAllContractsByEmpId(employeeId);
    }else{
      contractList = await _contractApiService.getActiveContractsByOrgId(employeeId, selectedOrg, Status.ENABLED);
    }
    setState(() {});
  }

  Future<void> _getServices(BuildContext context) async {
    bool isLoadService = await context.read<DataProvider>().loadActiveServiceType();
    if (!isLoadService) {
      if (mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження послуг (активних)");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AccessProvider accessProvider = context.watch<AccessProvider>();
    final DataProvider dataProvider = context.read<DataProvider>();
    final theme = Theme.of(context);
    CardDataModel modelView;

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
              if(widget.allContract) {
                   modelView = currentContract.toCardModelWithOrgView(dataProvider);}
              else {
                 modelView = currentContract.toCardModelView(dataProvider);
              }
              return Padding(
                padding: const EdgeInsets.all(14.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.all(Radius.circular(44)),
                  ),
                  child: Column(
                    children: [
                      DynamicViewCard(
                        viewId: true,
                        cardDataModel: modelView,
                        onPressButton: () => {_createOrUpdateContract(currentContract, employeeEntity?.id)},
                      ),

                      _buildSalaryTable(currentContract.salary),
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
          _employeeDataCard(employeeEntity),
          const Divider(),
          SizedBox(height: 20),
          if(widget.allContract)
            Text("Усі посади", style: Theme.of(context).textTheme.titleMedium)
          else
          Text(
            'Посади по філії "${accessProvider.organizationNameList.firstWhere((org) => org.id == accessProvider.selectedOrgId).organizationName}"',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          VigVamReloadButton(
            title: "Додати посаду",
            icon: Icons.add_circle_outline,
            onPressed: () {
              _createOrUpdateContract(
                ContractEmployeeResponseDto(
                  id: 0,
                  employee: widget.employeeId,
                  organization: accessProvider.selectedOrgId!,
                  masterEmployee: null,
                  salary: [],
                  role: RoleUser.EMPLOYEE,
                  disableDate: null,
                  activatedDate: null,
                  createdAt: null,
                  createdBy: null,
                  lastModifiedBy: null,
                  lastModifiedDate: null,
                  status: Status.ENABLED,
                ),
                widget.employeeId,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _employeeDataCard(EmployeeEntity? employeeEntity) {
    if (employeeEntity == null) {
      return Text("Дані Спеціаліста порожні");
    } else {
      CardDataModel cardDataModel = employeeEntity.toCardDataModelForUpdateByAdmin();
      return DynamicUpdateCard(
        viewId: true,
        cardDataModel: cardDataModel,
        onPressButton: (model) {
          _updateEmployee(model);
        },
        viewInfo: true,
        onPressInfo: () => _buildInfoDialog(employeeEntity.toCardDataModelAllData(context)),
        buttonText: "Редагувати",
        buttonIcon: Icons.cloud_upload,
        customStatusWidget: VigVamInputField.genericSwitch(
          context: context,
          initialState: cardDataModel.isEnabled ?? false,
          onActivate: () async => _employeeApiService.enableEmployee(cardDataModel.id),
          onDeactivate: () async => _employeeApiService.disableEmployee(cardDataModel.id),
          onComplete: (res) => {
            if (res) {setState(() {})},
          },
        ),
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
    final List<ServiceTypeResponseDto> services = context.watch<DataProvider>().getActiveServiceTypes();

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
          DataColumn(label: const Text("У вихідні")),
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
              DataCell(Text("${salary.weekendValue}")),
              DataCell(
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        // showDialog(
                        //   useSafeArea: false,
                        //   context: context,
                        //   builder: (context) => SalaryUpdateScreen(salary),
                        // );
                        showDialog(
                          context: context,
                          builder: (context) => InfoDialog(widget: _buildUpdateCardSalary(salary)),
                        );
                      },
                    ),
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

  Future<void> _createOrUpdateContract(ContractEmployeeResponseDto? currentContract, int? employeeId) async {
    final result = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      builder: (context) => CreateContractDialog(contract: currentContract, employeeId: employeeId),
    );
    if (result == true && mounted) {
      VigVamDialogs.showCustomSnackBar(context, "Контракт успішно збережено!");
      _contractListLoad(context, widget.employeeId, forceUpdate: true);
    }
  }

  Widget _buildUpdateCardSalary(SalaryResponseDto salary) {
    CardDataModel updateModel = salary.toCardUpdateDataModel(context);
    String serviceTypeName = context.read<DataProvider>().getActiveServiceTypes().firstWhereOrNull((s) => s.id == salary.serviceType)?.displayName ?? salary.serviceType.toString();;
    var styledRowList = [
      InfoDialog.buildStyledRow(context, "serviceType", serviceTypeName),
      InfoDialog.buildStyledRow(context, "lessonType", FieldMetadata.lessonTypeTranslations[salary.lessonType] ?? salary.lessonType),
    ];
    var infoContainer = InfoDialog.buildStyleContainer(context, styledRowList);

    return Column(
      children: [
        Text("Редагувати ЗП", style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 20,),
        infoContainer,
        DynamicUpdateCard(cardDataModel: updateModel, onPressButton: (s) {}, viewButton: false),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          spacing: 10,
          children: [
            IconButton(onPressed: () async {
              var res = await _contractApiService.disableSalary(salary.id);
              if(!mounted) return;
              if(res){
                VigVamDialogs.showCustomSnackBar(context, "Запис видалено");
                Navigator.of(context).pop();
              }else{
                VigVamDialogs.showCustomSnackBar(context, "Сталася помилка", isError: true);
              }
            }, icon: Icon(Icons.delete_outline, color: Colors.red,) ),
            ButtonSaveVigVam(onPressed: (){
              if(mounted) VigVamDialogs.showCustomSnackBar(context, "Цей сервіс у розробці", isError: true);
            })
          ],
        )
      ],
    );
  }
}
