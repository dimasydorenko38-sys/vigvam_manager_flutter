import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/notebook_schedule_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/schedule/notebook_service.dart';

class NoteBookCreate extends StatefulWidget {
  const NoteBookCreate({super.key, required this.selectedChildId, required this.context, this.onSave});

  final int? selectedChildId;
  final BuildContext context;
  final VoidCallback? onSave;

  @override
  State<NoteBookCreate> createState() => _NoteBookCreateState();
}

class _NoteBookCreateState extends State<NoteBookCreate> {
  final TextEditingController startTime = TextEditingController();
  final TextEditingController endTime = TextEditingController();
  final TextEditingController commentController = TextEditingController();
  late final TextEditingController periodDateController = TextEditingController();
  String orgName = "";
  String childName = "";
  bool _viewTime = false;

  late DateTime startDate;
  late DateTime endDate;

  bool allServicesChecked = true;
  final Map<ServiceTypeResponseDto, bool> serviceChecks = {};

  bool allLessonTypesChecked = true;
  final Map<String, bool> lessonTypeChecks = {};

  @override
  void initState() {
    super.initState();
    final accessProvider = context.read<AccessProvider>();
    final dataProvider = context.read<DataProvider>();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    startTime.text = FieldMetadata.formatTimeOfDay(const TimeOfDay(hour: 0, minute: 1));
    endTime.text = FieldMetadata.formatTimeOfDay(const TimeOfDay(hour: 23, minute: 59));
    startDate = tomorrow;
    endDate = tomorrow;
    periodDateController.text = _formatPeriod(startDate, endDate);

    _loadData(dataProvider, accessProvider);
  }

  Future<void> _loadData(DataProvider dataProvider, AccessProvider accessProvider) async {
    orgName =
        accessProvider.organizationNameList.firstWhereOrNull((o) => o.id == accessProvider.selectedOrgId)?.organizationName ??
        '_';
    childName = dataProvider.getChildName(widget.selectedChildId);

    await dataProvider.loadActiveServiceType();
    for (final type in accessProvider.lessonTypes) {
      lessonTypeChecks.putIfAbsent(type, () => true);
    }
    for (final service in dataProvider.getActiveServiceTypes()) {
      serviceChecks.putIfAbsent(service, () => true);
    }
    setState(() {});
  }

  @override
  void dispose() {
    startTime.dispose();
    endTime.dispose();
    periodDateController.dispose();
    commentController.dispose();
    super.dispose();
  }

  String _formatPeriod(DateTime start, DateTime end) {
    return "${FieldMetadata.formatDate(start, viewTime: false)} - ${FieldMetadata.formatDate(end, viewTime: false)}";
  }

  void _toggleServiceItem(ServiceTypeResponseDto key, bool? value) {
    setState(() {
      serviceChecks[key] = value ?? false;
      allServicesChecked = serviceChecks.values.every((v) => v);
    });
  }

  void _toggleLessonTypeItem(String key, bool? value) {
    setState(() {
      lessonTypeChecks[key] = value ?? false;
      allLessonTypesChecked = lessonTypeChecks.values.every((v) => v);
    });
  }

  Widget _checkTable({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
    double leftPadding = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: leftPadding),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: value,
                  onChanged: onChanged,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  // style: TextStyle(fontSize: 12.5, fontWeight: isBold ? FontWeight.w600 : FontWeight.normal),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Row(
            spacing: 2,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(orgName, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
              ),
              Flexible(
                child: Text(
                  childName,
                  style: theme.textTheme.titleSmall,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          VigVamInputField.getDateRangePickerField(
            context,
            periodDateController,
            "Період",
            onDatesSelected: (start, end) {
              setState(() {
                startDate = start;
                endDate = end;
                periodDateController.text = _formatPeriod(start, end);
              });
            },
            initialStart: startDate,
            initialEnd: endDate,
          ),

          if (_viewTime)
            Row(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                VigVamInputField.getTimePickerField(context: context, controller: startTime, labelText: "Початок"),
                VigVamInputField.getTimePickerField(context: context, controller: endTime, labelText: "Кінець"),
              ],
            ),
          _buildCheckerRow(),
          TextField(
            controller: commentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Коментар...",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 4),
          _buildSaveRow(theme),
        ],
      ),
    );
  }

  Row _buildCheckerRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...serviceChecks.entries.map(
                (entry) => _checkTable(
                  label: entry.key.displayName,
                  value: entry.value,
                  onChanged: (val) => _toggleServiceItem(entry.key, val),
                  leftPadding: 6,
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(height: 120, child: VerticalDivider(width: 1, thickness: 1)),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...lessonTypeChecks.entries.map(
                (entry) => _checkTable(
                  label: FieldMetadata.translateLessonType(entry.key),
                  value: entry.value,
                  onChanged: (val) => _toggleLessonTypeItem(entry.key, val),
                  leftPadding: 6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Row _buildSaveRow(ThemeData theme) {
    return Row(
      spacing: 10,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Spacer(),
        Text("додати час?", style: theme.textTheme.bodyMedium),
        Switch(
          value: _viewTime,
          onChanged: (newBool) {
            setState(() {
              _viewTime = newBool;
            });
          },
        ),
        Spacer(),
        ButtonSaveVigVam(
          onPressed: () async {
            final bool success = await _saveNotebook();
            if (!mounted) return;

            if (!success) {
              VigVamDialogs.showCustomSnackBar(
                context,
                "Помилка збереження",
                isError: true,
              );
              return;
            }

            if (widget.onSave != null) {
              widget.onSave!.call();
            } else if (widget.context.mounted && Navigator.of(widget.context).canPop()) {
              Navigator.of(widget.context).pop(true);
            }
          },
        ),
      ],
    );
  }

  Future<bool> _saveNotebook() async {
    final selectedServices = serviceChecks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    final selectedLessonTypes = lessonTypeChecks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final TimeOfDay sTime =
        FieldMetadata.parseTimeOfDay(startTime.text) ??
            const TimeOfDay(hour: 0, minute: 1);
    final TimeOfDay eTime =
        FieldMetadata.parseTimeOfDay(endTime.text) ??
            const TimeOfDay(hour: 23, minute: 59);

    final DateTime startDateTime = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
      sTime.hour,
      sTime.minute,
    );

    final DateTime endDateTime = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
      eTime.hour,
      eTime.minute,
    );
    NotebookPlanScheduleRequestDto notebook = NotebookPlanScheduleRequestDto(
      childId: widget.selectedChildId ?? 0,
      organizationId: context.read<AccessProvider>().selectedOrgId ?? 0,
      startDate: startDateTime,
      endDate: endDateTime,
      lessonTypeList: selectedLessonTypes,
      serviceTypeIds: selectedServices.map((s) => s.id).toSet(),
      message: commentController.text,
    );
    return NotebookService().createNotebook(notebook);
  }
}
