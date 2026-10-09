import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart'; // Для ScheduleColumnConfig
import 'package:vigvam_manager/service/employee_service/schedule/schedule_service.dart';

import 'schedule_cell_table_widget.dart';

class ScheduleTableWidget extends StatelessWidget {
  final ThemeData theme;
  final VoidCallback _reloadScheduleScreen;
  final ScheduleResponseDto scheduleDto;
  final List<ScheduleColumnConfig> columnsInSchedule;
  final Map<int, TableColumnWidth> dynamicColumnWidths;
  final String lessonTypeForTimeSetting;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>> lessons;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>> planningLessons;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>> conflicts;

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

  const ScheduleTableWidget({
    super.key,
    required this.theme,
    required this.scheduleDto,
    required this.columnsInSchedule,
    required this.dynamicColumnWidths,
    required this.lessonTypeForTimeSetting,
    required this.lessons,
    required this.planningLessons,
    required this.conflicts,
    required VoidCallback reloadScheduleScreen,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  @override
  Widget build(BuildContext context) {
    final timeSetting = scheduleDto.organization.settingLessonsTimesList[lessonTypeForTimeSetting];
    List<TimeOfDay> workTimesInSchedule = timeSetting != null
        ? ScheduleService.generateWorkTimes(timeSetting)
        : _defaultWorkTimes;

    bool hasOverflow = columnsInSchedule.any((col) {
      final dateMap = lessons[col.date]?[col.employeeId];
      final planDateMap = planningLessons[col.date]?[col.employeeId];
      final conflictDateMap = conflicts[col.date]?[col.employeeId];

      final overflowLessons = dateMap?[const TimeOfDay(hour: 99, minute: 0)] ?? [];
      final overflowPlans = planDateMap?[const TimeOfDay(hour: 99, minute: 0)] ?? [];
      final overflowConflicts = conflictDateMap?[const TimeOfDay(hour: 99, minute: 0)] ?? [];

      return overflowLessons.isNotEmpty || overflowPlans.isNotEmpty || overflowConflicts.isNotEmpty;
    });

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
        border: TableBorder.all(color: Colors.grey.shade300, width: 0.4),
        columnWidths: dynamicColumnWidths,
        children: [
          _buildDateRowHeader(),
          _buildEmployeeRow(),
          ...workTimesInSchedule.map((rowByTime) => _buildTimeRow(context, rowByTime)),
          if (hasOverflow) _buildOverflowRow(context),
        ],
      ),
    );
  }

  TableRow _buildDateRowHeader() {
    Color getDateBackgroundColor(DateTime date) {
      try {
        DateTime today = DateTime.now();
        DateTime normalizedDate = DateTime(date.year, date.month, date.day);
        DateTime normalizedToday = DateTime(today.year, today.month, today.day);
        DateTime normalizedTomorrow = normalizedToday.add(const Duration(days: 1));

        if (normalizedDate == normalizedToday) {
          return Colors.orange; // Сьогодні — помаранчевий
        } else if (normalizedDate == normalizedTomorrow) {
          return Colors.yellow; // Завтра — жовтий
        } else {
          bool isEven = date.day % 2 == 0;
          return isEven ? Colors.grey.shade400 : Colors.grey.shade200;
        }
      } catch (e) {
        return Colors.grey.shade200;
      }
    }

    return TableRow(
      decoration: BoxDecoration(color: Colors.grey.shade200),
      children: [
        Center(
          child: Text("Дата", style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
        ),
        for (var columnConfig in columnsInSchedule)
          Container(
            color: getDateBackgroundColor(columnConfig.date),
            padding: const EdgeInsets.all(8.0),
            child: Text(
              FieldMetadata.formatDate(columnConfig.date, viewTime: false, viewDayOfWeek: true),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: columnConfig.date.day % 2 == 0 && columnConfig.date.difference(DateTime.now()).inDays > 1
                    ? Colors.white
                    : Colors.black,
              ),
            ),
          ),
      ],
    );
  }

  TableRow _buildEmployeeRow() {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey.shade100),
      children: [
        Center(
          child: Text("Час", style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
        ),
        for (var columnConfig in columnsInSchedule)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(columnConfig.employeeName, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          ),
      ],
    );
  }

  TableRow _buildTimeRow(BuildContext context, TimeOfDay rowByTime) {
    return TableRow(
      children: [
        Center(
          child: Text(
            rowByTime.format(context),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        for (var columnConfig in columnsInSchedule)
          ScheduleCellWidget(
            columnConfig: columnConfig,
            rowByTime: rowByTime,
            lessonType: lessonTypeForTimeSetting,
            lessons: lessons[columnConfig.date]?[columnConfig.employeeId]?[rowByTime] ?? [],
            planLessons: planningLessons[columnConfig.date]?[columnConfig.employeeId]?[rowByTime] ?? [],
            conflicts: conflicts[columnConfig.date]?[columnConfig.employeeId]?[rowByTime] ?? [],
            reloadScheduleScreen: _reloadScheduleScreen,
          ),
      ],
    );
  }

  TableRow _buildOverflowRow(BuildContext context) {
    return TableRow(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.1),
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.5), width: 1.5),
          bottom: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.5), width: 1.5),
        ),
      ),
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text("OverFlow", style: theme.textTheme.displaySmall, textAlign: TextAlign.center),
          ),
        ),
        for (var columnConfig in columnsInSchedule)
          ScheduleCellWidget(
            columnConfig: columnConfig,
            rowByTime: const TimeOfDay(hour: 99, minute: 0),
            lessonType: lessonTypeForTimeSetting,
            lessons: lessons[columnConfig.date]?[columnConfig.employeeId]?[const TimeOfDay(hour: 99, minute: 0)] ?? [],
            planLessons:
                planningLessons[columnConfig.date]?[columnConfig.employeeId]?[const TimeOfDay(hour: 99, minute: 0)] ?? [],
            conflicts: conflicts[columnConfig.date]?[columnConfig.employeeId]?[const TimeOfDay(hour: 99, minute: 0)] ?? [],
            reloadScheduleScreen: _reloadScheduleScreen,
          ),
      ],
    );
  }
}
