import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/employee_entity.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/all_employee_screen/active_contract_list_screen.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';

class PersonalScreen extends StatefulWidget {
  const PersonalScreen({super.key});

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  final EmployeeApiService _employeeApiService = EmployeeApiService();
  Set<EmployeeEntity> employeeList = {};
  List<CardDataModel> employeeModels = [];

  @override
  void initState() {
    super.initState();
    _loadData(context);
  }

  @override
  Widget build(BuildContext context) {

    if (employeeModels.isEmpty) {
      return Scaffold(
        appBar: VigVamAppBar(showBubble: true),
        body: const Center(
          child: CircularProgressIndicator(), // або Text("Список порожній")
        ),
      );
    }

    return Scaffold(
      appBar: VigVamAppBar(showBubble: true),
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text("ID")),
              ...employeeModels.first.fields.map((field) {
                return DataColumn(label: Text(FieldMetadata.lookup(field.key).label));
              }),
              DataColumn(label: Text("")),
            ],
            rows: employeeModels.map((model) {
              return DataRow(
                cells: [
                  DataCell(Text(model.id.toString())),
                  ...model.fields.map((f) {
                    return DataCell(Text(f.value.toString()));
                  }),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            openDetails(model.id);
                          },
                          icon: Icon(Icons.create_outlined),
                        ),
                        VigVamInputField.genericSwitch(
                          context: context,
                          initialState: model.isEnabled!,
                          onActivate: () async => await _employeeApiService.enableEmployee(model.id),
                          onDeactivate: () async => await _employeeApiService.disableEmployee(model.id),
                          onComplete: (res) {
                            _loadData(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _loadData(BuildContext context) async {
    DataProvider dataProvider = context.read<DataProvider>();
    await dataProvider.loadAllEmployeeEntity();
    employeeList = dataProvider.allEmployeeEntity;
    employeeModels = employeeList.map((e) => e.toCardDataModelForTable(context)).toList();
    setState(() {});
  }

  void openDetails(int employeeId) {
    if (mounted) {
      showDialog(
        context: context,
        useSafeArea: false,
        builder: (context) => ActiveContractListScreen(employeeId: employeeId, allContract: true,),
      );
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити дані", isError: true);
    }
  }
}
