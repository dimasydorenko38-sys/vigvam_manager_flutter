import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/plan_schedule_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_schedule_table_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/schedule/schedule_service.dart';

class PlanScheduleScreen extends StatefulWidget {
  const PlanScheduleScreen({super.key});

  @override
  State<PlanScheduleScreen> createState() => _PlanScheduleScreenState();
}

class _PlanScheduleScreenState extends State<PlanScheduleScreen> {
  PlanScheduleDto? planScheduleDto;
  List<ScheduleColumnConfig> columnsInSchedule = [];
  Map<int, TableColumnWidth> dynamicColumnWidths = {0: const IntrinsicColumnWidth()};
  List<PlanningLessonResponseDto> individualLessons = [];
  List<PlanningLessonResponseDto> otherLessons = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final accessProvider = context.watch<AccessProvider>();
    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is PlanScheduleScreen);
    final int selectedIndexScreen = accessProvider.selectedScreenIndex;

    if (screenIndex == selectedIndexScreen) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    AccessProvider accessProvider = context.read<AccessProvider>();
    DataProvider dataProvider = context.read<DataProvider>();
    await dataProvider.loadActiveChildrenByOrg(accessProvider.selectedOrgId);
    planScheduleDto = await ScheduleService.loadPlanScheduleResponseDto(dataProvider);
    if (planScheduleDto != null) {
      columnsInSchedule.clear();
      for (var day in DayOfWeek.values.toSet()) {
        for (var employee in planScheduleDto!.employeesData) {
          columnsInSchedule.add(
            ScheduleColumnConfig(
              day: day,
              date: null,
              employeeId: employee.id,
              employeeName: "${employee.lastName} ${employee.name}",
            ),
          );
        }
      }
      individualLessons = planScheduleDto!.schedule.where((l) => l.lessonType == "INDIVIDUAL").toList();
      otherLessons = ScheduleService.excludeAndMergePlanLessonTypes(planScheduleDto!.schedule, ["INDIVIDUAL"]);
      for (int i = 0; i < columnsInSchedule.length; i++) {
        dynamicColumnWidths[i + 1] = const FixedColumnWidth(130.0);
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (planScheduleDto == null) {
      return VigVamIndexStackPage(child: Center(child: Text("Отримано порожні дані")));
    }

    final theme = Theme.of(context);
    return VigVamIndexStackPage(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 70, 0, 0),
        child: Column(
          spacing: 20,
          children: [
            Text("Плановий графік", style: theme.textTheme.titleMedium),
            PlanScheduleTableWidget(
              theme: theme,
              backgroundColor: const Color.fromARGB(87, 173, 253, 230),
              planScheduleDto: planScheduleDto!,
              scheduleByLessonType: individualLessons,
              columnsInSchedule: columnsInSchedule,
              dynamicColumnWidths: dynamicColumnWidths,
              lessonTypeForTimeSetting: "INDIVIDUAL",
              reloadScheduleScreen: _loadData,
            ),
            Divider(),
            Text("Групи план", style: theme.textTheme.titleMedium),
            PlanScheduleTableWidget(
              theme: theme,
              backgroundColor: const Color.fromARGB(115, 173, 253, 230),
              planScheduleDto: planScheduleDto!,
              scheduleByLessonType: otherLessons,
              columnsInSchedule: columnsInSchedule,
              dynamicColumnWidths: dynamicColumnWidths,
              lessonTypeForTimeSetting: "GROUP",
              reloadScheduleScreen: _loadData,
            ),
            const SizedBox(height: 400),
          ],
        ),
      ),
    );
  }
}
