import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/service/employee_service/schedule/schedule_service.dart';

import 'schedule_cell_table_widget.dart';

class ScheduleLayoutConstants {
  static const double headerHeight = 35.0; // Висота шапок (Дата, Час, Викладач)
  static const double columnWidth = 130.0; // Ширина стовпчика дня/викладача
  static const double timeColumnWidth = 50.0; // Ширина лівої колонки часу

  static const double baseCellHeight = 38.0; // Базова висота комірки для 1 елемента
  static const double lessonHeight = 70.0;
  static const double planHeight = 38.0;
  static const double conflictHeight = 35.0;

  static const double safetyPadding = 4.0;
}

class ScheduleTableWidget extends StatefulWidget {
  final ThemeData theme;
  final Color backgroundColor;
  final VoidCallback _reloadScheduleScreen;
  final ScheduleResponseDto scheduleDto;
  final List<ScheduleColumnConfig> columnsInSchedule;
  final Map<int, TableColumnWidth> dynamicColumnWidths;
  final String lessonTypeForTimeSetting;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>> lessons;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>> planningLessons;
  final Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>> conflicts;
  final List<TimeOfDay> workTimesInSchedule;

  static const TimeOfDay _overflowTime = TimeOfDay(hour: 0, minute: 0);

  static const List<TimeOfDay> _defaultWorkTimes = [
    TimeOfDay(hour: 09, minute: 0),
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

  static List<TimeOfDay> _initWorkTimes(ScheduleResponseDto scheduleDto, String lessonType) {
    final timeSetting = scheduleDto.organization.settingLessonsTimesList[lessonType];
    if (timeSetting != null) {
      return ScheduleService.generateWorkTimes(timeSetting);
    }
    return _defaultWorkTimes;
  }

  ScheduleTableWidget({
    super.key,
    required this.theme,
    required this.backgroundColor,
    required this.scheduleDto,
    required this.columnsInSchedule,
    required this.dynamicColumnWidths,
    required this.lessonTypeForTimeSetting,
    required this.lessons,
    required this.planningLessons,
    required this.conflicts,
    required VoidCallback reloadScheduleScreen,
  })  : _reloadScheduleScreen = reloadScheduleScreen,
        workTimesInSchedule = _initWorkTimes(scheduleDto, lessonTypeForTimeSetting);

  @override
  State<ScheduleTableWidget> createState() => _ScheduleTableWidgetState();
}

class _ScheduleTableWidgetState extends State<ScheduleTableWidget> {
  final ScrollController _scrollController = ScrollController();

  double _baseScale = 1.0;
  double _scale = 0.7;

  static const double _minScale = 0.5;
  static const double _maxScale = 1.0;

  double _s(double value) => value * _scale;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setScale(double rawScale, Offset localFocalPoint) {
    final double nextScale = rawScale.clamp(_minScale, _maxScale);
    if ((nextScale - _scale).abs() < 0.0001) return;

    final double prevScale = _scale;
    final double timeColW = ScheduleLayoutConstants.timeColumnWidth * prevScale;
    final double focalX = (localFocalPoint.dx - timeColW).clamp(0.0, double.infinity);

    final bool canScroll = _scrollController.hasClients && _scrollController.position.hasContentDimensions;
    final double oldOffset = canScroll ? _scrollController.offset : 0.0;
    final double newOffset = ((oldOffset + focalX) * (nextScale / prevScale)) - focalX;

    setState(() => _scale = nextScale);

    if (canScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final pos = _scrollController.position;
        _scrollController.jumpTo(newOffset.clamp(pos.minScrollExtent, pos.maxScrollExtent));
      });
    }
  }

  Map<TimeOfDay, double> _calculateRowHeights() {
    final Map<TimeOfDay, double> rowHeights = {};
    final double baseH = _s(ScheduleLayoutConstants.baseCellHeight);
    final double lessonH = _s(ScheduleLayoutConstants.lessonHeight);
    final double planH = _s(ScheduleLayoutConstants.planHeight);
    final double conflictH = _s(ScheduleLayoutConstants.conflictHeight);
    final double pad = _s(ScheduleLayoutConstants.safetyPadding);

    for (final rowByTime in widget.workTimesInSchedule) {
      double maxH = baseH;
      for (final col in widget.columnsInSchedule) {
        final d = col.date!;
        final id = col.employeeId;
        final l = widget.lessons[d]?[id]?[rowByTime]?.length ?? 0;
        final p = widget.planningLessons[d]?[id]?[rowByTime]?.length ?? 0;
        final c = widget.conflicts[d]?[id]?[rowByTime]?.length ?? 0;

        final double h = (l * lessonH) + (p * planH) + (c * conflictH) + pad;
        if (h > maxH) maxH = h;
      }
      rowHeights[rowByTime] = maxH;
    }
    return rowHeights;
  }

  @override
  Widget build(BuildContext context) {
    final rowHeights = _calculateRowHeights();
    final double headerH = _s(ScheduleLayoutConstants.headerHeight);
    final double baseH = _s(ScheduleLayoutConstants.baseCellHeight);
    final double totalHeight = (headerH * 2) +
        widget.workTimesInSchedule.fold<double>(0.0, (sum, t) => sum + (rowHeights[t] ?? baseH));

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTap: () => setState(() => _scale = 1.0),
      onScaleStart: (details) {
        if (details.pointerCount >= 2) _baseScale = _scale;
      },
      onScaleUpdate: (details) {
        if (details.pointerCount >= 2) {
          _setScale(_baseScale * details.scale, details.localFocalPoint);
        }
      },
      child: DecoratedBox(
        decoration: BoxDecoration(color: widget.backgroundColor),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStaticTimeColumn(context, rowHeights, headerH, baseH),
            Expanded(
              child: SizedBox(
                height: totalHeight,
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.columnsInSchedule.length,
                  itemBuilder: (context, index) => _buildColumn(
                    context,
                    widget.columnsInSchedule[index],
                    rowHeights,
                    headerH,
                    baseH,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticTimeColumn(
      BuildContext context,
      Map<TimeOfDay, double> rowHeights,
      double headerH,
      double baseH,
      ) {
    final double headerFont = (widget.theme.textTheme.displaySmall?.fontSize ?? 12) * _scale;
    final double bodyFont = (widget.theme.textTheme.bodyMedium?.fontSize ?? 12) * _scale;

    return SizedBox(
      width: _s(ScheduleLayoutConstants.timeColumnWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeaderBox("Дата", headerH, headerFont, Colors.transparent),
          _buildHeaderBox("Час", headerH, headerFont, Colors.transparent),
          for (final rowByTime in widget.workTimesInSchedule)
            Container(
              height: rowHeights[rowByTime] ?? baseH,
              alignment: Alignment.center,
              decoration: _rowDecoration(rowByTime == ScheduleTableWidget._overflowTime),
              child: Padding(
                padding: EdgeInsets.all(_s(4.0)),
                child: Text(
                  rowByTime != ScheduleTableWidget._overflowTime ? rowByTime.format(context) : "Over",
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: widget.theme.textTheme.bodyMedium?.copyWith(fontSize: bodyFont),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderBox(String text, double height, double fontSize, Color bgColor) {
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
      ),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: widget.theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: fontSize),
      ),
    );
  }

  Widget _buildColumn(
      BuildContext context,
      ScheduleColumnConfig columnConfig,
      Map<TimeOfDay, double> rowHeights,
      double headerH,
      double baseH,
      ) {
    return SizedBox(
      width: _s(ScheduleLayoutConstants.columnWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: Colors.grey.shade300, width: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDateHeaderCell(columnConfig, headerH),
            _buildEmployeeHeaderCell(columnConfig, headerH),
            for (final rowByTime in widget.workTimesInSchedule)
              _buildTimeCell(context, columnConfig, rowByTime, rowHeights[rowByTime] ?? baseH),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeaderCell(ScheduleColumnConfig columnConfig, double headerH) {
    final date = columnConfig.date!;
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);

    final Color bg = day == today
        ? Colors.orange
        : day == today.add(const Duration(days: 1))
        ? Colors.yellow
        : (date.day.isEven ? Colors.grey.shade400 : Colors.grey.shade200);

    final bool lightText = date.day.isEven && date.difference(now).inDays > 1;

    return Container(
      height: headerH,
      padding: EdgeInsets.all(_s(6.0)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
      ),
      child: Text(
        FieldMetadata.formatDate(date, viewTime: false, viewDayOfWeek: true),
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13 * _scale,
          color: lightText ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildEmployeeHeaderCell(ScheduleColumnConfig columnConfig, double headerH) {
    return Container(
      height: headerH,
      padding: EdgeInsets.all(_s(6.0)),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.4)),
      ),
      child: Text(
        columnConfig.employeeName,
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: widget.theme.textTheme.bodyMedium?.copyWith(
          fontSize: (widget.theme.textTheme.bodyMedium?.fontSize ?? 13) * _scale,
        ),
      ),
    );
  }

  Widget _buildTimeCell(
      BuildContext context,
      ScheduleColumnConfig columnConfig,
      TimeOfDay rowByTime,
      double cellHeight,
      ) {
    final bool isOverflow = rowByTime == ScheduleTableWidget._overflowTime;
    final d = columnConfig.date!;
    final id = columnConfig.employeeId;

    return Container(
      height: cellHeight,
      alignment: Alignment.center,
      decoration: _rowDecoration(isOverflow),
      child: ScheduleCellWidget(
        columnConfig: columnConfig,
        rowByTime: rowByTime,
        lessonType: widget.lessonTypeForTimeSetting,
        lessons: widget.lessons[d]?[id]?[rowByTime] ?? const [],
        shadowPlanLessons: widget.planningLessons[d]?[id]?[rowByTime] ?? const [],
        conflicts: widget.conflicts[d]?[id]?[rowByTime] ?? const [],
        reloadScheduleScreen: widget._reloadScheduleScreen,
        scale: _scale,
      ),
    );
  }

  BoxDecoration _rowDecoration(bool isOverflow) {
    return BoxDecoration(
      color: isOverflow ? const Color.fromARGB(25, 62, 154, 152) : Colors.transparent,
      border: Border(
        bottom: BorderSide(color: Colors.grey.shade300, width: 0.4),
        top: isOverflow
            ? BorderSide(color: widget.theme.colorScheme.outlineVariant.withOpacity(0.5), width: 1.5)
            : BorderSide.none,
      ),
    );
  }
}