import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/schedule/notebook_schedule_dto.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/notebook_plan/notebook_create.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/schedule/notebook_service.dart';

class NotebookPlan extends StatefulWidget {
  final List<NotebookPlanScheduleRequestDto> items;

  const NotebookPlan({super.key, this.items = const []});

  @override
  State<NotebookPlan> createState() => _NotebookPlanState();
}

class _NotebookPlanState extends State<NotebookPlan> {
  List<NotebookPlanScheduleRequestDto> _items = [];
  List<SelectableGenericItem<int>> childSelectList = [];
  int? _selectedChildId;


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accessProvider = context.watch<AccessProvider>();
    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is NotebookPlan);
    if (screenIndex == accessProvider.selectedScreenIndex) {
      _loadChildData();
    }
  }

  Future<void> _loadChildData() async {
    final dataProvider = context.read<DataProvider>();
    bool successChild = await dataProvider.loadActiveChildrenByOrg(dataProvider.accessProvider.selectedOrgId);
    await dataProvider.loadActiveServiceType();
    if (successChild) {
      childSelectList = dataProvider.getActiveChildren
          .map<SelectableGenericItem<int>>((c) => SelectableGenericItem<int>.fromChildEntity(c))
          .toList();
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити імена дітей", isError: true);
    }
    setState(() {});
  }

  Future<void> _loadNotebookData() async {
    if(_selectedChildId != null){
      _items = await NotebookService().findNotebooks(_selectedChildId, context.read<AccessProvider>().selectedOrgId, context);
      setState(() {

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    FieldMetadata metadata = FieldMetadata.lookup("childId");

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildTable(context),
        _buildPositionedButton(context, metadata, theme),
      ],
    );
  }

  Positioned _buildPositionedButton(BuildContext context, FieldMetadata metadata, ThemeData theme) {
    return Positioned(
        bottom: 100,
        left: 30,
        right: 30,
        child: Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: VigVamInputField.getDropdownGeneric(
                context: context,
                placeholder: metadata.label,
                icon: Icon(metadata.icon),
                startValue: _selectedChildId,
                items: childSelectList,
                onChanged: (newChildId) => {_selectedChildId = newChildId, _loadNotebookData()},
              ),
            ),
            FloatingActionButton.small(
              heroTag: 'notebook_plan_add_fab',
              onPressed: () async {
                if (_selectedChildId == null) {
                  VigVamDialogs.showCustomSnackBar(context, "Оберіть дитину зі списку", isError: true);
                  return;
                }

                final shouldReload = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => InfoDialog(
                    widget: NoteBookCreate(
                      selectedChildId: _selectedChildId!,
                      context: dialogContext,
                      onSave: () {
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      },
                    ),
                  ),
                );

                if (shouldReload == true && mounted) {
                  _loadNotebookData();
                }
              },
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
              child: const Icon(Icons.add),
            ),
          ],
        ),
      );
  }

  Widget _buildTable(BuildContext context) {
    if (_items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 48, 16, 160),
        child: Center(child: Text('Немає нотатків на цього клієнта')),
      );
    }

    final theme = Theme.of(context);
    final now = DateTime.now();
    final mutedTextStyle = TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.45));
    final pastRowColor = WidgetStatePropertyAll(theme.colorScheme.onSurface.withValues(alpha: 0.04));
    final DataProvider dataProvider = context.read<DataProvider>();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(8, 40, 16, 96),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 18,
          columns: const [
            DataColumn(label: Text('')),
            DataColumn(label: Text('Початок')),
            DataColumn(label: Text('Кінець')),
            DataColumn(label: Text('Типи занять')),
            DataColumn(label: Text('Послуги (ID)')),
            DataColumn(label: Text('Повідомлення')),
          ],
          rows: _items.map((item) {
            final isPast = item.endDate != null && item.endDate!.isBefore(now);
            final textStyle = isPast ? mutedTextStyle : null;

            
            return DataRow(
              color: isPast ? pastRowColor : null,
              cells: [
                DataCell(
                  Opacity(
                    opacity: isPast ? 0.1 : 1.0,
                    child: ButtonSaveVigVam(
                      text: "Off",
                      onPressed: () async{
                        bool success = await NotebookService().disableNotebook(item.id);
                        if(success && context.mounted) VigVamDialogs.showCustomSnackBar(context, "Запис видалено");
                        if(!success && context.mounted) VigVamDialogs.showCustomSnackBar(context, "Виникла помилка", isError:  true);
                        _loadNotebookData();
                      },
                      icon: Icons.power_settings_new,
                    ),
                  ),
                ),
                DataCell(Text(FieldMetadata.formatDate(item.startDate, viewTime: true, viewDayOfWeek: true), style: textStyle)),
                DataCell(
                  Text(
                    item.endDate != null ? FieldMetadata.formatDate(item.endDate!, viewTime: true, viewDayOfWeek: true) : '—',
                    style: textStyle,
                  ),
                ),
                DataCell(Text(item.lessonTypeList.isEmpty ? '—' : item.lessonTypeList.map((l) => FieldMetadata.translateLessonType(l)).join(', '), style: textStyle)),
                DataCell(Text(item.serviceTypeIds.isEmpty ? '—' : item.serviceTypeIds.map((id) => dataProvider.activeServiceTypes[id]?.displayName ?? id.toString).join(', '), style: textStyle)),
                DataCell(Text(item.message, style: textStyle)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

