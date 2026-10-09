import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/children/%D1%81hild_name_response_dto.dart';
import 'package:vigvam_manager/dto/user/children/child_entity_dto.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/children_screens/child_dialog_helper.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/clients_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/client_services/child_api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  List<ChildEntity> children = [];
  int lastOrgForLoadChildren = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final accessProvider = context.watch<AccessProvider>();
    final dataProvider = context.read<DataProvider>();

    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is ChildrenScreen);
    final int selectedIndexScreen = accessProvider.selectedScreenIndex;

    if (screenIndex == selectedIndexScreen) {
      _loadChildren(accessProvider.selectedOrgId, dataProvider);
    }
  }

  void _loadChildren(int? selectedOrgId, DataProvider dataProvider) async {
    if (lastOrgForLoadChildren != selectedOrgId || children.isEmpty) {
      bool successLoading = await dataProvider.loadActiveChildrenByOrg(selectedOrgId);
      children = dataProvider.getActiveChildren;
      log("successLoading = $successLoading");
      lastOrgForLoadChildren = selectedOrgId ?? 0;
      setState(() {});
      if (!successLoading) {
        if (mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження\nсписку дітей");
      }
    }
  }

  bool _sortAscending = true;
  int? _sortColumnIndex;

  void _sort<T>(Comparable<T> Function(ChildEntity child) getField, int columnIndex, bool ascending) {
    children.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending ? Comparable.compare(aValue, bValue) : Comparable.compare(bValue, aValue);
    });

    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return VigVamIndexStackPage(child: Column(children: [const SizedBox(height: 50), buildTableChildren()]));
  }

  SingleChildScrollView buildTableChildren() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        sortAscending: _sortAscending,
        sortColumnIndex: _sortColumnIndex,
        columns: [
          DataColumn(
            label: const Text('ID'),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.id, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text("Ім'я"),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.name, columnIndex, ascending);
            },
          ),

          DataColumn(
            label: const Text('Прізвище'),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.lastName, columnIndex, ascending);
            },
          ),

          DataColumn(
            label: const Text('По батькові'),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.secondName, columnIndex, ascending);
            },
          ),

          DataColumn(
            label: const Text('Дата народження'),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.birthdayDate.millisecondsSinceEpoch, columnIndex, ascending);
            },
          ),

          DataColumn(
            label: const Text('Статус'),
            onSort: (columnIndex, ascending) {
              _sort((child) => child.status.name, columnIndex, ascending);
            },
          ),

          DataColumn(label: const Text("Деталі")),
        ],
        rows: children.map((child) {
          return DataRow(
            cells: [
              DataCell(Text(child.id.toString())),
              DataCell(Text(child.name)),
              DataCell(Text(child.lastName)),
              DataCell(Text(child.secondName)),
              DataCell(Text(FieldMetadata.formatDate(child.birthdayDate, viewTime: false))),
              DataCell(Text(child.status.name)),
              DataCell(
                IconButton(
                  onPressed: () {
                    ChildDialogHelper.showChildDetails(context, child.id);
                    // _getDetailsById(context, child.id);
                  },
                  icon: Icon(Icons.info_outline),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
