import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/info_dialog_screen.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/add_all_lessons_by_plan.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/lessons_widgets/lesson_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_table_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/schedule/schedule_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late TextEditingController schedulePeriodController;
  late DateTime startDate;
  late DateTime endDate;
  ScheduleResponseDto? scheduleDto;
  Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>>> groupedLessonsMap = {};
  Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>>> groupedPlanningLessons = {};
  Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>>> groupedConflicts = {};
  List<ScheduleColumnConfig> columnsInSchedule = [];
  Map<int, TableColumnWidth> dynamicColumnWidths = {0: const IntrinsicColumnWidth()};

  @override
  void initState() {
    super.initState();

    startDate = DateTime.now();
    endDate = startDate.add(const Duration(days: 1));
    schedulePeriodController = TextEditingController(
      text: "${FieldMetadata.formatDate(startDate, viewTime: false)} - ${FieldMetadata.formatDate(endDate, viewTime: false)}",
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final accessProvider = context.watch<AccessProvider>();
    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is ScheduleScreen);
    final int selectedIndexScreen = accessProvider.selectedScreenIndex;

    if (screenIndex == selectedIndexScreen) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    AccessProvider accessProvider = context.read<AccessProvider>();
    DataProvider dataProvider = context.read<DataProvider>();
    await dataProvider.loadActiveChildrenByOrg(accessProvider.selectedOrgId);
    scheduleDto = await ScheduleService.loadScheduleResponseDto(dataProvider, startDate, endDate);

    if (scheduleDto != null) {
      groupedLessonsMap = ScheduleService.buildGroupedLessons(scheduleDto!);
      groupedPlanningLessons = ScheduleService.buildGroupedPlanningLessons(scheduleDto!);
      groupedConflicts = ScheduleService.buildGroupedConflicts(scheduleDto!);

      columnsInSchedule.clear();
      scheduleDto!.schedule.forEach((date, daySchedule) {
        for (var empId in daySchedule.employeeIds) {
          final employee = scheduleDto!.employeesData.firstWhere(
            (e) => e.id == empId,
            orElse: () => EmployeeNameResponseDto(id: empId, name: "id: $empId", lastName: ""),
          );
          columnsInSchedule.add(
            ScheduleColumnConfig(day: null, date: date, employeeId: empId, employeeName: "${employee.lastName} ${employee.name}"),
          );
        }
      });

      for (int i = 0; i < columnsInSchedule.length; i++) {
        dynamicColumnWidths[i + 1] = const FixedColumnWidth(130.0); // фіксована ширина під дату та ім'я
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    schedulePeriodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (scheduleDto == null) {
      return Scaffold(
        body: Column(
          spacing: 50,
          children: [
            _buildDateHeader(context, theme),
            Center(child: Text('Помилка завантаження даних', style: theme.textTheme.titleMedium)),
          ],
        ),
      );
    }

    return VigVamIndexStackPage(
      child: Column(
        spacing: 20,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(0, 60, 0, 0), child: _buildDateHeader(context, theme)),
          ScheduleTableWidget(
            theme: theme,
            backgroundColor: Colors.transparent,
            scheduleDto: scheduleDto!,
            columnsInSchedule: columnsInSchedule,
            dynamicColumnWidths: dynamicColumnWidths,
            lessonTypeForTimeSetting: "INDIVIDUAL",
            lessons: groupedLessonsMap["INDIVIDUAL"] ?? {},
            planningLessons: groupedPlanningLessons["INDIVIDUAL"] ?? {},
            conflicts: groupedConflicts["INDIVIDUAL"] ?? {},
            reloadScheduleScreen: () => _loadData(),
          ),
          Divider(),
          Text("Групові заняття", style: theme.textTheme.titleMedium),
          ScheduleTableWidget(
            theme: theme,
            backgroundColor: const Color.fromARGB(81, 240, 213, 255),
            scheduleDto: scheduleDto!,
            columnsInSchedule: columnsInSchedule,
            dynamicColumnWidths: dynamicColumnWidths,
            lessonTypeForTimeSetting: "GROUP",
            lessons: ScheduleService.getLessonsExcludingType(groupedLessonsMap, ["INDIVIDUAL"]),
            planningLessons: ScheduleService.getPlanLessonExcludingType(groupedPlanningLessons, ["INDIVIDUAL"]),
            conflicts: ScheduleService.getConflictExcludingType(groupedConflicts, ["INDIVIDUAL"]),
            reloadScheduleScreen: () => _loadData(),
          ),
          const SizedBox(height: 400),
        ],
      ),
    );
  }

  Row _buildDateHeader(BuildContext context, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      spacing: 4,
      children: [
        IconButton(
          onLongPress: () {
            if (context.mounted) {
              showDialog(
                context: context,
                builder: (context) => InfoDialog(widget: AddAllLessonsByPlan(groupedPlanningLessons)),
              ).then((isSaved) async {
                if (isSaved == true) {
                  await _loadData();
                  log("оновив");
                } else {
                  log("Зміни скасовано");
                }
              });
            }
          },
          onPressed: () {
            if (context.mounted) {
              showDialog(context: context, builder: (context) => LessonWidget(lesson: null)).then((isSaved) async {
                if (isSaved == true) {
                  await _loadData();
                } else {
                  log("Зміни скасовано");
                }
              });
            }
          },
          icon: Icon(Icons.add_reaction_outlined),
          iconSize: 19,
          color: theme.colorScheme.secondary,
        ),
        VigVamInputField.getDateRangePickerField(
          context,
          schedulePeriodController,
          "Період",
          onDatesSelected: (start, end) {
            setState(() {
              startDate = start;
              endDate = end;
              schedulePeriodController.text =
                  "${FieldMetadata.formatDate(start, viewTime: false)} - ${FieldMetadata.formatDate(end, viewTime: false)}";
            });
            _loadData();
          },
          initialStart: DateTime.now(),
          initialEnd: DateTime.now().add(Duration(days: 1)),
        ),
        IconButton(
          padding: const EdgeInsets.all(0),
          onPressed: () {
            _loadData();
          },
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }
}

class ScheduleColumnConfig {
  final DayOfWeek? day;
  final DateTime? date;
  final int employeeId;
  final String employeeName;

  ScheduleColumnConfig({required this.employeeId, required this.employeeName, this.day, this.date});
}
