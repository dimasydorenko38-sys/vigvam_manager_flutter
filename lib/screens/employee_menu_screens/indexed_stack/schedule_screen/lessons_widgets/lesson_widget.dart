import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/children_screens/child_dialog_helper.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/clients_screens/client_dialog_helper.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';

class LessonWidget extends StatefulWidget {
  final LessonResponseDto? lesson;
  final DateTime? dateCell;
  final TimeOfDay? timeCell;
  final int? employeeIdCell;
  final String? lessonTypeCell;

  const LessonWidget({super.key, this.lesson, this.dateCell, this.timeCell, this.employeeIdCell, this.lessonTypeCell});

  @override
  State<LessonWidget> createState() => _LessonWidgetState();
}

class _LessonWidgetState extends State<LessonWidget> {
  late LessonResponseDto lesson;
  late TextEditingController _commentsController = TextEditingController();
  late TextEditingController _dateStartController = TextEditingController();
  late TextEditingController _timeStartController = TextEditingController();
  late TextEditingController _dateEndController = TextEditingController();
  late TextEditingController _timeEndController = TextEditingController();

  List<SelectableGenericItem> lessonStatuses = [];
  List<SelectableGenericItem> lessonTypes = [];
  List<SelectableGenericItem> organizations = [];
  List<SelectableGenericItem> serviceTypes = [];
  List<SelectableGenericItem> employeeNames = [];
  List<SelectableGenericItem> childrenNames = [];
  final FieldMetadata lessonStatusMetadata = FieldMetadata.lookup("lessonStatus");
  final FieldMetadata lessonTypeMetadata = FieldMetadata.lookup("lessonType");
  final FieldMetadata organizationMetadata = FieldMetadata.lookup("organizationId");
  final FieldMetadata serviceMetadata = FieldMetadata.lookup("serviceType");
  final FieldMetadata employeeMetadata = FieldMetadata.lookup("employeeId");
  final FieldMetadata childMetadata = FieldMetadata.lookup("childId");

  bool _acceptEndDate = false;

  @override
  void initState() {
    super.initState();
    final AccessProvider accessProvider = context.read<AccessProvider>();
    final DataProvider dataProvider = context.read<DataProvider>();

    final bool isNew = widget.lesson == null;
    final bool isCellData = widget.dateCell != null;

    if (isNew) {
      // Створюємо порожню заготовку з null для ID, щоб випадаючі списки були порожніми
      lesson = LessonResponseDto(
        id: 0,
        lessonStatus: "WAIT",
        // Дефолтний статус можна залишити або теж зробити пустим
        lessonType: "",
        lessonCategory: "WINDOW",
        lessonDateTime: DateTime.now(),
        lessonEndTime: null,
        comments: "",
        serviceTypeId: 0,
        organizationId: accessProvider.selectedOrgId ?? 0,
        employeeId: 0,
        childId: null,
      );
    } else {
      lesson = widget.lesson!.copyWith();
    }
    _dateStartController = TextEditingController(
      text: isNew ? "" : FieldMetadata.formatDate(lesson.lessonDateTime, viewTime: false, viewDayOfWeek: false),
    );
    _timeStartController = TextEditingController(
      text: isNew ? "" : FieldMetadata.formatTimeOfDay(TimeOfDay.fromDateTime(lesson.lessonDateTime)),
    );

    _dateEndController = TextEditingController(
      text: (lesson.lessonEndTime != null)
          ? FieldMetadata.formatDate(lesson.lessonEndTime, viewTime: false, viewDayOfWeek: false)
          : "",
    );
    _timeEndController = TextEditingController(
      text: lesson.lessonEndTime != null ? FieldMetadata.formatTimeOfDay(TimeOfDay.fromDateTime(lesson.lessonEndTime!)) : '',
    );
    if (isCellData) {
      lesson.lessonType = widget.lessonTypeCell ?? "";
      lesson.employeeId = widget.employeeIdCell ?? 0;

      DateTime initialDate = widget.dateCell ?? DateTime.now();
      DateTime combinedDateTime = DateTime(
        initialDate.year,
        initialDate.month,
        initialDate.day,
        widget.dateCell?.hour ?? DateTime.now().hour,
        widget.dateCell?.minute ?? DateTime.now().minute,
      );
      lesson.lessonDateTime = combinedDateTime;
      _dateStartController = TextEditingController(
        text: FieldMetadata.formatDate(lesson.lessonDateTime, viewTime: false, viewDayOfWeek: false),
      );
      _timeStartController = TextEditingController(text: FieldMetadata.formatTimeOfDay(widget.timeCell));
    }

    _commentsController = TextEditingController(text: lesson.comments);
    _loadAsyncData(accessProvider, dataProvider);
  }

  Future<void> _loadAsyncData(AccessProvider accessProvider, DataProvider dataProvider) async {
    await dataProvider.loadAllServiceType();
    await dataProvider.loadEmployeeNamesByOrg(accessProvider.selectedOrgId);
    await dataProvider.loadActiveChildrenByOrg(accessProvider.selectedOrgId);
    setState(() {
      lessonTypes = accessProvider.lessonTypes.map((t) => SelectableGenericItem.lessonTypeFromListString(t)).toList();
      lessonStatuses = accessProvider.lessonStatuses.map((s) => SelectableGenericItem.lessonStatusFromListString(s)).toList();
      organizations = accessProvider.organizationNameList
          .map((o) => SelectableGenericItem.fromOrganizationResponseDto(o))
          .toList();
      serviceTypes = dataProvider.allServiceTypes
          .map((service) => SelectableGenericItem.fromServiceTypeResponseDto(service))
          .toList();
      employeeNames = dataProvider.getEmployeeNamesByOrg(accessProvider.selectedOrgId)
          .map((e) => SelectableGenericItem.fromEmployeeNameDto(e))
          .toList();
      childrenNames = dataProvider.getActiveChildren.map((ch) => SelectableGenericItem.fromChildEntity(ch)).toList();
    });
  }

  @override
  void dispose() {
    _commentsController.dispose();
    _dateStartController.dispose();
    _timeStartController.dispose();
    _dateEndController.dispose();
    _timeEndController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InfoDialog(
      widget: Column(
        spacing: 10,
        children: [
          _buildRowHeader(theme),
          const Divider(height: 0),
          _buildStatusRow(context),
          _buildLessonTypeRow(context),
          const Divider(),
          _buildChildRow(context),
          _buildStartTimeRow(context),
          _buildSwitchRow(),
          if (_acceptEndDate) _buildEndTimeRow(context),
          TextField(
            controller: _commentsController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: "Коментар", border: OutlineInputBorder(), isDense: true),
          ),
          const Divider(),
          _buildButtonsRow(),
        ],
      ),
    );
  }

  Row _buildButtonsRow() {
    return Row(
      spacing: 3,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: Icon(FieldMetadata.lookup("clientId").icon),
          onPressed: () async {
            final DataProvider dataProvider = context.read<DataProvider>();
            final int ordId = dataProvider.accessProvider.selectedOrgId!;
            await dataProvider.loadActiveChildrenByOrg(ordId);
            if (mounted)
              ClientDialogHelper.showClientDetails(context, dataProvider.activeChildrenMap[ordId]?[lesson.childId]?.clientId);
          },
        ),
        IconButton(
          icon: Icon(childMetadata.icon),
          onPressed: () {
            ChildDialogHelper.showChildDetails(context, lesson.childId);
          },
        ),
        const SizedBox(width: 20),
        ButtonSaveVigVam(
          onPressed: () {
            saveLesson(context);
          },
        ),
      ],
    );
  }

  Row _buildSwitchRow() {
    return Row(
      spacing: 3,
      children: [
        const SizedBox(width: 12),
        Text("Змінити час завершення?"),
        const Spacer(),
        Switch(
          value: _acceptEndDate,
          onChanged: (value) {
            setState(() {
              _acceptEndDate = value;
            });
          },
        ),
      ],
    );
  }

  void saveLesson(BuildContext context) async {
    lesson.lessonDateTime = FieldMetadata.combineDateAndTime(_dateStartController.text, _timeStartController.text);
    lesson.comments = _commentsController.text;
    if (_acceptEndDate) {
      lesson.lessonEndTime = FieldMetadata.combineDateAndTime(_dateEndController.text, _timeEndController.text);
    } else {
      lesson.lessonEndTime = null;
    }

    try {
      if (await LessonsService().updateLesson(lesson, context)) {
        if (mounted) {
          if(context.mounted)VigVamDialogs.showCustomSnackBar(context, "Урок створено (${FieldMetadata.translateLessonType(lesson.lessonType)})");
        }
        if (mounted) {
          if(context.mounted)Navigator.pop(context, true);
        }
      }else {
        if(context.mounted)VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true);
      }
    } catch (e) {
      if (mounted) {
        if(context.mounted)VigVamDialogs.showCustomSnackBar(context, "Помилка зберігання", isError: true);
      }
    }
  }

  Row _buildEndTimeRow(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(child: VigVamInputField.getDatePickerField(context, _dateEndController, "Дата")),
        VigVamInputField.getTimePickerField(context: context, controller: _timeEndController, labelText: "Завершення"),
      ],
    );
  }

  Row _buildStartTimeRow(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(child: VigVamInputField.getDatePickerField(context, _dateStartController, "Дата")),
        VigVamInputField.getTimePickerField(context: context, controller: _timeStartController, labelText: "Початок"),
      ],
    );
  }

  Row _buildChildRow(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: employeeMetadata.label,
            icon: Icon(employeeMetadata.icon),
            startValue: lesson.employeeId,
            items: employeeNames,
            onChanged: (newType) => setState(() {
              lesson.employeeId = newType ?? 0;
            }),
          ),
        ),
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: childMetadata.label,
            icon: Icon(childMetadata.icon),
            startValue: lesson.childId,
            items: childrenNames,
            onChanged: (newType) => setState(() {
              lesson.childId = newType ?? 0;
            }),
          ),
        ),
      ],
    );
  }

  Row _buildLessonTypeRow(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: lessonTypeMetadata.label,
            icon: Icon(lessonTypeMetadata.icon),
            startValue: lesson.lessonType,
            items: lessonTypes,
            onChanged: (newType) => setState(() {
              lesson.lessonType = newType ?? "";
            }),
          ),
        ),
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: serviceMetadata.label,
            icon: Icon(serviceMetadata.icon),
            startValue: lesson.serviceTypeId,
            items: serviceTypes,
            onChanged: (newValue) => setState(() {
              lesson.serviceTypeId = newValue ?? 0;
            }),
          ),
        ),
      ],
    );
  }

  Row _buildStatusRow(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: organizationMetadata.label,
            icon: Icon(organizationMetadata.icon),
            startValue: lesson.organizationId,
            items: organizations,
            onChanged: (value) => setState(() {
              lesson.organizationId = value!;
            }),
          ),
        ),
        Expanded(
          child: VigVamInputField.getDropdownGeneric(
            context: context,
            placeholder: lessonStatusMetadata.label,
            icon: Icon(lessonStatusMetadata.icon),
            startValue: lesson.lessonStatus,
            items: lessonStatuses,
            onChanged: (newStatus) => setState(() {
              lesson.lessonStatus = newStatus!;
            }),
          ),
        ),
      ],
    );
  }

  Row _buildRowHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("ID:  ${lesson.id}", style: theme.textTheme.titleSmall),
        Chip(
          label: Text(FieldMetadata.translateCategory(lesson.lessonCategory), style: theme.textTheme.titleSmall),
          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
          side: BorderSide(
            color: theme.colorScheme.primary.withOpacity(0.3), // або Colors.transparent, якщо взагалі без бордера
            width: 1.0, // товщина (можна поставити 0.5 для дуже тонкого)
          ),
          // Також заокруглення можна скоригувати за потреби через shape:
          shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
        ),
      ],
    );
  }
}
