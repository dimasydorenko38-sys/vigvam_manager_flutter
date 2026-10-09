import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/client_dialog_helper.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/client_services/client_api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  List<ClientEntity> clients = [];
  int lastOrgForLoadChildren = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final accessProvider = context.watch<AccessProvider>();
    final dataProvider = context.read<DataProvider>();

    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is ClientsScreen);
    final int selectedIndexScreen = accessProvider.selectedScreenIndex;

    if (screenIndex == selectedIndexScreen) {
      _loadClients(accessProvider.selectedOrgId, dataProvider);
    }
  }

  void _loadClients(int? selectedOrgId, DataProvider dataProvider) async {
    if (lastOrgForLoadChildren != selectedOrgId || clients.isEmpty) {
      if (await dataProvider.loadActiveClientByOrg(selectedOrgId)) {
        clients = dataProvider.activeClientsMap[selectedOrgId] ?? [];
        lastOrgForLoadChildren = selectedOrgId ?? 0;
        setState(() {});
      } else {
        if (mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження\nсписку клієнтів");
      }
    }
  }

  bool _sortAscending = true;
  int? _sortColumnIndex;

  void _sort<T>(Comparable<T> Function(ClientEntity client) getField, int columnIndex, bool ascending) {
    clients.sort((a, b) {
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
    return VigVamIndexStackPage(child: Column(children: [const SizedBox(height: 50), buildTableClients()]));
  }

  SingleChildScrollView buildTableClients() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        sortAscending: _sortAscending,
        sortColumnIndex: _sortColumnIndex,
        columns: [
          DataColumn(
            label: const Text('ID'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.id, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text('Логін'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.login, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text("Ім'я"),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.name, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text('Телефон'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.phone, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text('Джерело'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.source, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text('Дата створення'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.createdDate?.millisecondsSinceEpoch ?? 0, columnIndex, ascending);
            },
          ),
          DataColumn(
            label: const Text('Статус'),
            onSort: (columnIndex, ascending) {
              _sort((client) => client.status.name, columnIndex, ascending);
            },
          ),
          DataColumn(label: const Text("Деталі")),
        ],
        rows: clients.map((client) {
          return DataRow(
            cells: [
              DataCell(Text(client.id.toString())),
              DataCell(Text(client.login)),
              DataCell(Text(client.name)),
              DataCell(Text(client.phone)),
              DataCell(Text(client.source)),
              DataCell(Text(client.createdDate != null ? FieldMetadata.formatDate(client.createdDate!, viewTime: false) : '-')),
              DataCell(Text(client.status.name)),
              DataCell(
                IconButton(
                  onPressed: () {
                    ClientDialogHelper.showClientDetails(context, client.id);
                  },
                  icon: const Icon(Icons.info_outline),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

