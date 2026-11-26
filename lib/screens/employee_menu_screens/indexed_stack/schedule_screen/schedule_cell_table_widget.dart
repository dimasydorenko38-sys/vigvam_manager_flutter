import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/alarm_icon.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/lessons_widgets/lesson_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_table_widget.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';
import 'lessons_widgets/lesson_card_widget.dart';
import 'lessons_widgets/plann_lesson_shadow_widget.dart';
import 'schedule_screen.dart';

class ScheduleCellWidget extends StatelessWidget {
  final VoidCallback _reloadScheduleScreen;
  final ScheduleColumnConfig columnConfig;
  final TimeOfDay rowByTime;
  final String lessonType;
  final List<LessonResponseDto> lessons;
  final List<PlanningLessonResponseDto> shadowPlanLessons;
  final List<ConflictResponseDto> conflicts;
  final double scale;

  const ScheduleCellWidget({
    super.key,
    required this.columnConfig,
    required this.rowByTime,
    required this.lessonType,
    required this.lessons,
    required this.shadowPlanLessons,
    required this.conflicts,
    required VoidCallback reloadScheduleScreen,
    this.scale = 1.0,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  Widget _buildItem({
    required Widget child,
    required double width,
    required double baseHeight,
  }) {
    final double targetHeight = (baseHeight * scale).clamp(1.0, double.infinity);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: SizedBox(
        width: width,
        height: targetHeight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: SizedBox(
            width: width / scale,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (lessons.isEmpty && shadowPlanLessons.isEmpty && conflicts.isEmpty) {
      return RepaintBoundary(
        child: GestureDetector(
          onTap: () => _onCellTap(),
          onDoubleTapDown: (details) => _onCellDoubleTap(context, details),
          onLongPressStart: (details) => _selectedMenuCell(details, context),
          child: const ColoredBox(
            color: Colors.transparent,
            child: SizedBox(height: double.infinity, width: double.infinity),
          ),
        ),
      );
    }

    // final double padH =  scale;
    // final double padV = scale;

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () => _onCellTap(),
        onDoubleTapDown: (details) => _onCellDoubleTap(context, details),
        onLongPressStart: (details) => _selectedMenuCell(details, context),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: scale, vertical: scale),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double availableWidth = constraints.maxWidth;

              return ClipRect(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      for (int i = 0; i < conflicts.length; i++) ...[
                        _buildItem(
                          width: availableWidth,
                          baseHeight: ScheduleLayoutConstants.conflictHeight,
                          child: AlarmIconWidget(
                            onPressed: () {
                              log(
                                "Конфлікт - ${conflicts[i].lessonType}, ${conflicts[i].factId} конфліктує з планом ${conflicts[i].planId}",
                              );
                            },
                          ),
                        ),
                      ],
                      for (int i = 0; i < lessons.length; i++) ...[
                        _buildItem(
                          width: availableWidth,
                          baseHeight: ScheduleLayoutConstants.lessonHeight,
                          child: LessonCardWidget(lesson: lessons[i], reloadScheduleScreen: _reloadScheduleScreen),
                        ),
                      ],
                      if (lessons.isEmpty)
                        for (int i = 0; i < shadowPlanLessons.length; i++) ...[
                          _buildItem(
                            width: availableWidth,
                            baseHeight: ScheduleLayoutConstants.planHeight,
                            child: PlanLessonShadowWidget(
                              planLesson: shadowPlanLessons[i],
                              columnConfig: columnConfig,
                              reloadScheduleScreen: _reloadScheduleScreen,
                            ),
                          ),
                        ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _onCellTap() {}

  void _onCellDoubleTap(BuildContext context, TapDownDetails details) {
    final position = details.globalPosition;
    final infoText =
        "${FieldMetadata.lessonTypeTranslations[lessonType]}\n${FieldMetadata.formatDate(columnConfig.date, viewTime: false, viewDayOfWeek: true)}\n${columnConfig.employeeName}";
    final timeText = rowByTime.format(context);

    _showCellInfoPopup(context, position, infoText, 90, 100);
    _showCellInfoPopup(context, position, timeText, 140, 15);
  }

  void _showCellInfoPopup(BuildContext context, Offset position, String text, int left, int top) {
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: position.dx - left,
        top: position.dy - top,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 200),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(scale: value, child: child),
              );
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
              ),
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(overlayEntry);
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry?.remove();
      overlayEntry = null;
    });
  }

  void _selectedMenuCell(LongPressStartDetails details, BuildContext context) async {
    final DataProvider dataProvider = context.read<DataProvider>();
    final String childNameForPaste = dataProvider.getChildName(dataProvider.copyLesson?.childId ?? 0);

    final position = details.globalPosition;
    final OverlayState? overlayState = Overlay.maybeOf(context);
    if (overlayState == null) return;
    final RenderBox overlay = overlayState.context.findRenderObject() as RenderBox;

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final menuBackgroundColor = isDarkMode ? theme.cardColor : Colors.black;
    final contentColor = isDarkMode ? theme.colorScheme.onSurface : Colors.white;

    final selectedValue = await showMenu<String>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      elevation: 6.0,
      color: menuBackgroundColor,
      position: RelativeRect.fromRect(Rect.fromPoints(position, position), Offset.zero & overlay.size),
      items: [
        PopupMenuItem<String>(
          value: 'create',
          child: Row(
            children: [
              Icon(Icons.add, size: 20, color: contentColor),
              const SizedBox(width: 8),
              Text(
                'Записати тут',
                style: TextStyle(color: contentColor, fontWeight: FontWeight.normal),
              ),
            ],
          ),
        ),
        if (dataProvider.copyLesson != null)
          PopupMenuItem<String>(
            value: 'paste',
            child: SizedBox(
              width: 220,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.paste, size: 20, color: contentColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Вставити $childNameForPaste',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: contentColor, fontWeight: FontWeight.normal),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    switch (selectedValue) {
      case 'create':
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => LessonWidget(
              lesson: null,
              dateCell: columnConfig.date,
              timeCell: rowByTime,
              employeeIdCell: columnConfig.employeeId,
              lessonTypeCell: lessonType,
            ),
          ).then((isSaved) async {
            if (isSaved == true) {
              _reloadScheduleScreen();
            } else {
              log("Зміни скасовано");
            }
          });
        }
        break;
      case 'paste':
        LessonResponseDto? copyLesson = dataProvider.copyLesson;
        if (copyLesson == null) {
          if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Скопіюйте потрібне заняття", isError: true);
          return;
        } else if (lessonType != copyLesson.lessonType) {
          if (context.mounted) {
            VigVamDialogs.showCustomSnackBar(
              context,
              "Помилковий тип уроку\nТаблиця - ${FieldMetadata.translateLessonType(lessonType)}\nЗаняття - ${FieldMetadata.translateLessonType(copyLesson.lessonType)}",
              isError: true,
            );
          }
          return;
        } else {
          copyLesson.employeeId = columnConfig.employeeId;
          copyLesson.lessonEndTime = null;
          copyLesson.lessonDateTime = DateTime(
            columnConfig.date!.year,
            columnConfig.date!.month,
            columnConfig.date!.day,
            rowByTime.hour,
            rowByTime.minute,
          );
          dataProvider.copyLesson = null;
          if (context.mounted) {
            if (await LessonsService().updateLesson(copyLesson, context)) {
              if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Заняття перенесено");
            } else {
              if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження", isError: true);
            }
          }

          _reloadScheduleScreen();
        }
        break;
    }
  }
}