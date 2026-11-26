import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_lesson_widgets/plan_lesson_card_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_lesson_widgets/plan_lesson_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/alarm_icon.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/lessons_widgets/lesson_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';


class PlanScheduleCellWidget extends StatelessWidget {
  final VoidCallback _reloadScheduleScreen;
  final ScheduleColumnConfig columnConfig;
  final TimeOfDay rowByTime;
  final String lessonType;
  final List<PlanningLessonResponseDto> planningLessons;

  const PlanScheduleCellWidget({
    super.key,
    required this.columnConfig,
    required this.rowByTime,
    required this.lessonType,
    required VoidCallback reloadScheduleScreen,
    required this.planningLessons,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  @override
  Widget build(BuildContext context) {
    if (planningLessons.isEmpty) {
      return GestureDetector(
        onTap: () => _onCellTap(),
        onDoubleTapDown: (details) => _onCellDoubleTap(context, details),
        onLongPressStart: (details) => _selectedMenuCell(details, context),
        child: const ColoredBox(
          color: Colors.transparent,
          child: SizedBox(height: 40, width: double.infinity),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _onCellTap(),
      onDoubleTapDown: (details) => _onCellDoubleTap(context, details),
      onLongPressStart: (details) => _selectedMenuCell(details, context),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < planningLessons.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                PlanLessonCardWidget(planningLesson: planningLessons[i], reloadScheduleScreen: _reloadScheduleScreen,),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onCellTap() {}

  void _onCellDoubleTap(BuildContext context, TapDownDetails details) {
    final position = details.globalPosition;
    final infoText =
        "${FieldMetadata.lessonTypeTranslations[lessonType]}\n${columnConfig.employeeName}";
    final timeText = '${columnConfig.day?.shortName}\n${rowByTime.format(context)}';

    _showCellInfoPopup(context, position, infoText, 90, 100);
    _showCellInfoPopup(context, position, timeText, 140, 25);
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
        if (dataProvider.copyPlanLesson != null)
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
            builder: (context) => PlanLessonWidget(
              lesson: null,
              dateCell: columnConfig.day,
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
        PlanningLessonResponseDto? copyLesson = dataProvider.copyPlanLesson;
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
          copyLesson.lessonDayOfWeek = columnConfig.day ??  DayOfWeek.MONDAY;
          dataProvider.copyLesson = null;
          if (context.mounted) {
            if (await LessonsService().updatePlanLesson(copyLesson, context)) {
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
