import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/user/clients/client_entity_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/client_dialog_helper.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';


class ClientsSuperAdminScreen extends StatefulWidget {
  const ClientsSuperAdminScreen({super.key});

  @override
  State<ClientsSuperAdminScreen> createState() => _ClientsSuperAdminScreenState();
}

class _ClientsSuperAdminScreenState extends State<ClientsSuperAdminScreen> {
  List<ClientEntity> allClients = [];

  @override
  void initState() {
    super.initState();
    DataProvider dataProvider = context.read<DataProvider>();
    _loadAllClients(dataProvider);
  }

  void _loadAllClients(DataProvider dataProvider) async {
    if(await dataProvider.loadAllClients()){
      allClients = dataProvider.allClients;
      setState(() {

      });
      log(allClients.toString());
    }else{
      if(mounted){
        VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження даних клієнтів", isError: true);
      }
    }
  }

  bool _sortAscending = true;
  int? _sortColumnIndex;

  void _sort<T>(Comparable<T> Function(ClientEntity client) getField, int columnIndex, bool ascending) {
    DataProvider dataProvider = context.read<DataProvider>();
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
      dataProvider.allClients.sort((a, b) => ascending ? getField(a).compareTo(getField(b) as T) : getField(b).compareTo(getField(a) as T));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: VigVamAppBar(showBubble: true),
      body: allClients.isEmpty
          ? const Center(child: Text("Дані відсутні"))
          : SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            sortColumnIndex: _sortColumnIndex,
            sortAscending: _sortAscending,
            columns: [
              DataColumn(
                label: const Text('ID'),
                onSort: (index, ascending) => _sort((client) => client.id, index, ascending),
              ),
              DataColumn(
                label: const Text('Дата створення'),
                onSort: (index, ascending) => _sort(
                      (client) => client.createdDate?.millisecondsSinceEpoch ?? 0,
                  index,
                  ascending,
                ),
              ),
              DataColumn(
                label: const Text("Ім'я"),
                onSort: (index, ascending) => _sort((client) => client.name, index, ascending),
              ),
              DataColumn(label: const Text('Телефон')),
              DataColumn(
                label: const Text('Джерело'),
                onSort: (index, ascending) => _sort((client) => client.source ?? '', index, ascending),
              ),
              DataColumn(label: const Text('ID Організації')),
              DataColumn(
                label: const Text('Статус'),
                onSort: (index, ascending) => _sort((client) => client.status.toString(), index, ascending),
              ),
              DataColumn(label: const Text('')),
            ],
            rows: allClients.map((client) {
              final orgLink = client.organizationLinks.isNotEmpty ? client.organizationLinks.first : null;

              return DataRow(
                cells: [
                  DataCell(Text(client.id.toString())),
                  DataCell(Text(FieldMetadata.formatDate(client.createdDate, viewTime: false))),
                  DataCell(Text(client.name)),
                  DataCell(Text(client.phone)),
                  DataCell(Text(client.source ?? '-')),
                  DataCell(Text(orgLink?.organizationId.toString() ?? 'Немає')),
                  DataCell((Text(client.status.name)),
                  ),
                  DataCell(
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      onPressed: () {
                        ClientDialogHelper.showClientDetails(context, client.id);
                      },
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

}
