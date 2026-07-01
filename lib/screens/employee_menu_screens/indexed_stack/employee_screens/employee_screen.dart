import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/info_screen.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/employee_screens/contract_list_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final EmployeeApiService _employeeApiService = EmployeeApiService();
  List<EmployeeNameResponseDto> _currentEmployeeNames = [];
  bool _isLoading = false;
  int? _lastLoadedOrgId;

  void _loadCurrentEmployeeNames(int? selectedOrgId, DataProvider dataProvider, AccessProvider accessProvider) async {
    // 1. ЗАХИСТ ВІД ЦИКЛУ: якщо ми вже завантажували дані для цієї організації
    if (_lastLoadedOrgId == selectedOrgId) return;

    if (accessProvider.isDevProcess) {
      _currentEmployeeNames = MockData().employeeNameByOrgMap[selectedOrgId] ?? [];
      _lastLoadedOrgId = selectedOrgId; // Оновлюємо кеш
      setState(() {});
    } else {
      if (_isLoading) return;

      _isLoading = true;
      bool employeeIsLoading = await dataProvider.loadEmployeeNamesByOrg(selectedOrgId!);

      if(!employeeIsLoading && mounted){
        VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити список працівників");
        _isLoading = false;
      }

      // Оновлюємо стан
      _currentEmployeeNames = dataProvider.employeeActiveNamesByOrgMap[selectedOrgId] ?? [];
      _lastLoadedOrgId = selectedOrgId; // ТІЛЬКИ ПІСЛЯ успішного запиту

      _isLoading = false;
      setState(() {});
    }
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accessProvider = context.read<AccessProvider>();
    final dataProvider = context.read<DataProvider>();

    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is EmployeeScreen);

    if(screenIndex == accessProvider.selectedScreenIndex) {
      _loadCurrentEmployeeNames(accessProvider.selectedOrgId, dataProvider, accessProvider);
    }
  }


  bool isChecked = false;

  void handleCheckboxChanged(bool? newValue) {
    setState(() {
      isChecked = newValue ?? false;
      log("Стан чекбоксу: $isChecked");
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AccessProvider accessProvider = context.watch<AccessProvider>();
    final DataProvider dataProvider = context.watch<DataProvider>();

    return Material(
      color: Colors.transparent,
      child: Center(
        child: ListView.builder(
          itemCount: _currentEmployeeNames.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  spacing: 5.0,
                  children: [
                    Row(
                      spacing: 2,
                      children: [
                        Checkbox(value: isChecked, onChanged: handleCheckboxChanged),
                        Text("не активні", style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.secondary)),
                      ],
                    ),
                    VigVamReloadButton(onPressed: (){_loadCurrentEmployeeNames(accessProvider.selectedOrgId, dataProvider, accessProvider);}),
                  ],
                ),
              );
            }
            final dataIndex = index - 1;
            CardDataModel cardDataModel = _currentEmployeeNames[dataIndex].toCardModel();

            return DynamicViewCard(
              cardDataModel: cardDataModel,
              onPressButton: () {
                _openDetails(cardDataModel.id, accessProvider.selectedOrgId!);
              },
              buttonText: "Контракти",
              buttonIcon: Icons.content_paste_outlined,
              viewId: true,
              viewInfo:  true,
              onPressInfo: () {_showInfoDialog(context,cardDataModel.id, accessProvider);},
            );
          },
        ),
      ),
    );
  }

  void _openDetails(int employeeId, int orgId) {
    if (mounted) {
      showDialog(context: context, useSafeArea: false, builder: (context) => ContractsListScreen(employeeId: employeeId));
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити дані", isError: true);
    }
  }


  void _showInfoDialog(BuildContext context, int employeeId, AccessProvider accessProvider) async {
    if(accessProvider.selectedOrgId == null){
      VigVamDialogs.showCustomSnackBar(context, "Необхідно обрати організацію", isError: true);
      return;
    }

    EmployeeEntity? employeeEntity;

    if(accessProvider.isDevProcess) {
      employeeEntity = MockData().employeeEntity;
    } else {
      employeeEntity = await _employeeApiService.getEmployeeEntity(context, employeeId, accessProvider.selectedOrgId);
    }
    if(!mounted) return;
    if(employeeEntity == null){
      VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true);
      return;
    }

    CardDataModel model = employeeEntity.toCardDataModelAllData(context);

    Widget data = InfoDialog.buildStyleContainer(context,
      model.fields.map((f) => InfoDialog.buildStyledRow(context, f.key, f.value)).toList(),
    );

    showDialog(
      context: context,
      builder: (context) => InfoDialog(widget: data)
      );
  }
}
