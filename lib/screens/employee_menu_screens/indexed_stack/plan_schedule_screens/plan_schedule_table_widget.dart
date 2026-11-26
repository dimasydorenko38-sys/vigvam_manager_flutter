import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/plan_schedule_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_key_object.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_schedule_cell_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/service/employee_service/schedule/schedule_service.dart';

class PlanScheduleLayoutConstants {
  static const double headerHeight = 33.0;
  static const double columnWidth = 130.0;
  static const double timeColumnWidth = 50.0;

  static const double baseCellHeight = 38.0;
  static const double planHeight = 70.0;
  static const double safetyPadding = 2.0;
}

class PlanScheduleTableWidget extends StatelessWidget {
  final ThemeData theme;
  final Color backgroundColor;
  final VoidCallback _reloadScheduleScreen;
  final PlanScheduleDto planScheduleDto;
  final List<PlanningLessonResponseDto> scheduleByLessonType;
  final List<ScheduleColumnConfig> columnsInSchedule;
  final Map<int, TableColumnWidth> dynamicColumnWidths;
  final String lessonTypeForTimeSetting;
  final List<TimeOfDay> workTimesInSchedule;
  final Map<ScheduleKeyObject, List<PlanningLessonResponseDto>> lessonsMap;

  static const List<TimeOfDay> _defaultWorkTimes = [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 10, minute: 0),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 13, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 15, minute: 0),
    TimeOfDay(hour: 16, minute: 0),
    TimeOfDay(hour: 17, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
  ];

  static List<TimeOfDay> _initWorkTimes(PlanScheduleDto scheduleDto, String lessonType) {
    final timeSetting = scheduleDto.organization.settingLessonsTimesList[lessonType];
    if (timeSetting != null) {
      return ScheduleService.generateWorkTimes(timeSetting);
    }
    return _defaultWorkTimes;
  }

  static Map<ScheduleKeyObject, List<PlanningLessonResponseDto>> _buildLessonMap({
    required List<TimeOfDay> workTimes,
    required List<PlanningLessonResponseDto> allLessons,
    required SettingLessonsTimeResponseDto? settingOrg,
  }) {
    final Map<ScheduleKeyObject, List<PlanningLessonResponseDto>> map = {};
    if (settingOrg == null) return map;


    for (var lesson in allLessons) {
      bool foundStandardSlot = false;

      for (TimeOfDay time in workTimes) {
        if (ScheduleService.findPlanLessonByTime(settingOrg, time, lesson)) {
          var key = ScheduleKeyObject(
            dayOfWeek: lesson.lessonDayOfWeek,
            date: null,
            timeOfDay: time,
            employeeId: lesson.employeeId,
          );

          map.putIfAbsent(key, () => []).add(lesson);
          foundStandardSlot = true;
          break;
        }
      }

      if (!foundStandardSlot) {
        var fallbackKey = ScheduleKeyObject(
          dayOfWeek: lesson.lessonDayOfWeek,
          date: null,
          timeOfDay: const TimeOfDay(hour: 0, minute: 0),
          employeeId: lesson.employeeId,
        );

        map.putIfAbsent(fallbackKey, () => []).add(lesson);
      }
    }

    return map;
  }

  const PlanScheduleTableWidget._({
    super.key,
    required this.theme,
    required this.backgroundColor,
    required VoidCallback reloadScheduleScreen,
    required this.planScheduleDto,
    required this.scheduleByLessonType,
    required this.columnsInSchedule,
    required this.dynamicColumnWidths,
    required this.lessonTypeForTimeSetting,
    required this.workTimesInSchedule,
    required this.lessonsMap,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  factory PlanScheduleTableWidget({
    Key? key,
    required ThemeData theme,
    required Color backgroundColor,
    required VoidCallback reloadScheduleScreen,
    required PlanScheduleDto planScheduleDto,
    required List<PlanningLessonResponseDto> scheduleByLessonType,
    required List<ScheduleColumnConfig> columnsInSchedule,
    required Map<int, TableColumnWidth> dynamicColumnWidths,
    required String lessonTypeForTimeSetting,
  }) {
    final workTimes = _initWorkTimes(planScheduleDto, lessonTypeForTimeSetting);
    final map = _buildLessonMap(
      workTimes: workTimes,
      allLessons: scheduleByLessonType,
      settingOrg: planScheduleDto.organization.settingLessonsTimesList[lessonTypeForTimeSetting],
    );
    return PlanScheduleTableWidget._(
      key: key,
      theme: theme,
      backgroundColor: backgroundColor,
      reloadScheduleScreen: reloadScheduleScreen,
      planScheduleDto: planScheduleDto,
      scheduleByLessonType: scheduleByLessonType,
      columnsInSchedule: columnsInSchedule,
      dynamicColumnWidths: dynamicColumnWidths,
      lessonTypeForTimeSetting: lessonTypeForTimeSetting,
      workTimesInSchedule: workTimes,
      lessonsMap: map,
    );
  }

  Map<TimeOfDay, double> _calculateRowHeights() {
    final Map<TimeOfDay, double> rowHeights = {};

    for (var rowByTime in workTimesInSchedule) {
      double maxHeightInThisRow = PlanScheduleLayoutConstants.baseCellHeight;

      for (var columnConfig in columnsInSchedule) {
        final key = ScheduleKeyObject(
          date: null,
          dayOfWeek: columnConfig.day,
          timeOfDay: rowByTime,
          employeeId: columnConfig.employeeId,
        );
        final planCount = lessonsMap[key]?.length ?? 0;

        double currentHeight =
            (planCount * PlanScheduleLayoutConstants.planHeight) + PlanScheduleLayoutConstants.safetyPadding;
        if (currentHeight == 0) {
          currentHeight = PlanScheduleLayoutConstants.baseCellHeight;
        }
        if (currentHeight > maxHeightInThisRow) {
          maxHeightInThisRow = currentHeight;
        }
      }

      rowHeights[rowByTime] = maxHeightInThisRow;
    }

    return rowHeights;
  }

  @override
  Widget build(BuildContext context) {
    final rowHeights = _calculateRowHeights();

    return DecoratedBox(
      decoration: BoxDecoration(color: backgroundColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStaticTimeColumn(context, rowHeights),
          Expanded(
            child: SizedBox(
              height:
              (PlanScheduleLayoutConstants.headerHeight * 2) +
                  workTimesInSchedule.fold<double>(
                    0.0,
                        (sum, time) => sum + (rowHeights[time] ?? PlanScheduleLayoutConstants.baseCellHeight),
                  ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: columnsInSchedule.length,
                itemBuilder: (context, index) {
                  return _buildColumn(context, columnsInSchedule[index], rowHeights);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaticTimeColumn(BuildContext context, Map<TimeOfDay, double> rowHeights) {
    return Container(
      width: PlanScheduleLayoutConstants.timeColumnWidth,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: PlanScheduleLayoutConstants.headerHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
            ),
            child: Text("Дата", style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
          ),
          Container(
            height: PlanScheduleLayoutConstants.headerHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
            ),
            child: Text(
              "Час",
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          for (var rowByTime in workTimesInSchedule)
            Container(
              height: rowHeights[rowByTime] ?? PlanScheduleLayoutConstants.baseCellHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rowByTime == const TimeOfDay(hour: 00, minute: 00)
                    ? const Color.fromARGB(25, 62, 154, 152)
                    : Colors.transparent,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300, width: 0.4),
                  top: rowByTime == const TimeOfDay(hour: 00, minute: 00)
                      ? BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.5), width: 1.5)
                      : BorderSide.none,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  rowByTime != const TimeOfDay(hour: 00, minute: 00) ? rowByTime.format(context) : "Over",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildColumn(BuildContext context, ScheduleColumnConfig columnConfig, Map<TimeOfDay, double> rowHeights) {
    return SizedBox(
      width: PlanScheduleLayoutConstants.columnWidth,
      child: Container(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.grey.shade300, width: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDayHeaderCell(columnConfig),
            _buildEmployeeHeaderCell(columnConfig),
            for (var rowByTime in workTimesInSchedule)
              _buildTimeCell(
                context,
                columnConfig,
                rowByTime,
                rowHeights[rowByTime] ?? PlanScheduleLayoutConstants.baseCellHeight,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayHeaderCell(ScheduleColumnConfig columnConfig) {
    final DayOfWeek? day = columnConfig.day;
    final Color cellColor = (day != null && day.index % 2 == 0) ? Colors.teal.shade200 : Colors.teal.shade50;

    return Container(
      height: PlanScheduleLayoutConstants.headerHeight,
      padding: const EdgeInsets.all(8.0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cellColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
      ),
      child: Text(
        day?.shortName ?? '',
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEmployeeHeaderCell(ScheduleColumnConfig columnConfig) {
    return Container(
      height: PlanScheduleLayoutConstants.headerHeight,
      padding: const EdgeInsets.all(8.0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
      ),
      child: Text(
        columnConfig.employeeName,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildTimeCell(
      BuildContext context,
      ScheduleColumnConfig columnConfig,
      TimeOfDay rowByTime,
      double cellHeight,
      ) {
    final bool isOverflow = rowByTime == const TimeOfDay(hour: 00, minute: 00);
    final cellLessons =
        lessonsMap[ScheduleKeyObject(
          date: null,
          dayOfWeek: columnConfig.day,
          timeOfDay: rowByTime,
          employeeId: columnConfig.employeeId,
        )] ??
            [];

    return Container(
      height: cellHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isOverflow ? const Color.fromARGB(25, 62, 154, 152) : Colors.transparent,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 0.4),
          top: isOverflow
              ? BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.5), width: 1.5)
              : BorderSide.none,
        ),
      ),
      child: PlanScheduleCellWidget(
        columnConfig: columnConfig,
        rowByTime: rowByTime,
        lessonType: lessonTypeForTimeSetting,
        planningLessons: cellLessons,
        reloadScheduleScreen: _reloadScheduleScreen,
      ),
    );
  }
}