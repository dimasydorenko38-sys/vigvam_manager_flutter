import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/all_employee_screen/active_contract_list_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/employee_screens/contract_list_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class AllEmployeeScreen extends StatefulWidget {
  const AllEmployeeScreen({super.key});

  @override
  State<AllEmployeeScreen> createState() => _AllEmployeeScreenState();
}

class _AllEmployeeScreenState extends State<AllEmployeeScreen> {
  final EmployeeApiService _employeeApiService = EmployeeApiService();
  List<EmployeeEntity> _currentEmployeeList = [];
  bool _isLoading = false;
  int? _lastLoadedOrgId;
  bool _viewWithOutContract = false;
  int? _sortColumnIndex;
  bool _isAscending = true;

  void _loadCurrentEmployeeNames(
    int? selectedOrgId,
    DataProvider dataProvider,
    AccessProvider accessProvider, {
    bool forceReload = false,
  }) async {
    if (!forceReload && _lastLoadedOrgId == selectedOrgId) return;

    if (accessProvider.isDevProcess) {
      _currentEmployeeList = MockData().allEmployeeEntityByOrgMap[selectedOrgId] ?? [];
      _lastLoadedOrgId = selectedOrgId; // Оновлюємо кеш
    } else {
      if (_isLoading) return;

      _isLoading = true;
      int currentOrgId;
      if (_viewWithOutContract) {
        currentOrgId = 0;
      } else {
        currentOrgId = selectedOrgId!;
      }
      bool employeeIsLoading = await dataProvider.loadAllEmployeeByOrg(selectedOrgId!);

      if (!employeeIsLoading && mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити список працівників");
        _isLoading = false;
      }

      _currentEmployeeList = dataProvider.allEmployeeEntityByOrgMap[selectedOrgId] ?? [];
      _lastLoadedOrgId = accessProvider.selectedOrgId!; // ТІЛЬКИ ПІСЛЯ успішного запиту

      _isLoading = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accessProvider = context.read<AccessProvider>();
    final dataProvider = context.read<DataProvider>();

    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is AllEmployeeScreen);

    if (screenIndex == accessProvider.selectedScreenIndex) {
      if (_lastLoadedOrgId != accessProvider.selectedOrgId) {
        if (_viewWithOutContract) {
          setState(() {
            _viewWithOutContract = false;
          });
        }
      }
      _loadCurrentEmployeeNames(accessProvider.selectedOrgId, dataProvider, accessProvider);
    }
  }
  

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AccessProvider accessProvider = context.watch<AccessProvider>();
    final DataProvider dataProvider = context.watch<DataProvider>();

    return  VigVamIndexStackPage(
        child: Column(
          children: [
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 5.0,
                children: [
                  Row(
                    spacing: 20,
                    children: [
                      Switch(
                        value: _viewWithOutContract,
                        onChanged: (val) {
                          setState(() {
                            _viewWithOutContract = val;
                            _lastLoadedOrgId = null; // Примусовий скид, щоб запит виконавсь знову
                          });
                          // Викликаємо оновлення даних
                          final accessProvider = context.read<AccessProvider>();
                          final dataProvider = context.read<DataProvider>();
                          if (val) {
                            _loadCurrentEmployeeNames(0, dataProvider, accessProvider);
                          } else {
                            _loadCurrentEmployeeNames(accessProvider.selectedOrgId, dataProvider, accessProvider);
                          }
                        },
                      ),
                      Text("показати без посад", style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.secondary)),
                    ],
                  ),
                ],
              ),
            ),
            _buildTableData(_currentEmployeeList),
          ],
        ),
      );
  }

  void openDetails(int employeeId) {
    if (mounted) {
      showDialog(
        context: context,
        useSafeArea: false,
        builder: (context) => ActiveContractListScreen(employeeId: employeeId),
      );
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити дані", isError: true);
    }
  }

  void showInfoDialog(int employeeId) async {
    AccessProvider accessProvider = context.read<AccessProvider>();
    if (accessProvider.selectedOrgId == null) {
      VigVamDialogs.showCustomSnackBar(context, "Необхідно обрати організацію", isError: true);
      return;
    }

    EmployeeEntity? employeeEntity;

    if (accessProvider.isDevProcess) {
      employeeEntity = MockData().employeeEntity;
    } else {
      employeeEntity = await _employeeApiService.getEmployeeEntity(context, employeeId, accessProvider.selectedOrgId);
    }
    if (!mounted) return;
    if (employeeEntity == null) {
      VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true);
      return;
    }

    CardDataModel model = employeeEntity.toCardDataModelAllData(context);

    Widget data = InfoDialog.buildStyleContainer(
      context,
      model.fields.map((f) => InfoDialog.buildStyledRow(context, f.key, f.value)).toList(),
    );

    showDialog(
      context: context,
      builder: (context) => InfoDialog(widget: data),
    );
  }

  Widget _buildTableData(List<EmployeeEntity> currentEmployee) {
    List<CardDataModel> cardDataModelList = currentEmployee.map((e) => e.toCardDataModelForTable(context)).toList();

    if (currentEmployee.isEmpty) return const Center(child: Text("Немає даних"));

    // Функція для сортування
    void onSort(int columnIndex, bool ascending) {
      setState(() {
        _sortColumnIndex = columnIndex;
        _isAscending = ascending;

        currentEmployee.sort((a, b) {
          // Отримуємо значення для сортування
          final aVal = columnIndex == 0 ? a.id : a.toCardDataModelAllData(context).fields[columnIndex - 1].value;
          final bVal = columnIndex == 0 ? b.id : b.toCardDataModelAllData(context).fields[columnIndex - 1].value;

          return ascending ? aVal.toString().compareTo(bVal.toString()) : bVal.toString().compareTo(aVal.toString());
        });
      });
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        sortColumnIndex: _sortColumnIndex,
        sortAscending: _isAscending,
        columnSpacing: 18,
        columns: [
          DataColumn(label: Text("ID"), onSort: (colIndex, asc) => onSort(colIndex, asc)),
          ...cardDataModelList.first.fields.map((f) {
            return DataColumn(label: Text(FieldMetadata.lookup(f.key).label), onSort: (colIndex, asc) => onSort(colIndex, asc));
          }),
          DataColumn(label: Text("Посади")),
          DataColumn(label: Text("")),
          DataColumn(label: Text("Cтатус")),
        ],
        rows: cardDataModelList.map((model) {
          return DataRow(
            cells: [
              DataCell(Text(model.id.toString())),
              ...model.fields.map((f) {
                return DataCell(Text(f.value.toString()));
              }),
              DataCell(
                IconButton(
                  onPressed: () {
                    openDetails(model.id);
                  },
                  icon: Icon(Icons.create_outlined),
                ),
              ),
              DataCell(
                IconButton(
                  onPressed: () {
                    showInfoDialog(model.id);
                  },
                  icon: Icon(Icons.info_outline),
                ),
              ),
              DataCell(
                VigVamInputField.genericSwitch(
                  context: context,
                  initialState: model.isEnabled!,
                  onActivate: () async => _employeeApiService.enableEmployee(model.id),
                  onDeactivate: () async => _employeeApiService.disableEmployee(model.id),
                  onComplete: (res) => {
                    if (res) {setState(() {
                      DataProvider dp = context.read<DataProvider>();
                      dp.allEmployeeEntityByOrgMap.clear();
                      _loadCurrentEmployeeNames(dp.accessProvider.selectedOrgId, dp, dp.accessProvider, forceReload: true);
                      _viewWithOutContract = false;
                    })},
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
