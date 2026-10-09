import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/alarm_icon.dart';
import 'lessons_widgets/lesson_card_widget.dart';
import 'lessons_widgets/plann_lesson_card_widget.dart';
import 'schedule_screen.dart';

class ScheduleCellWidget extends StatelessWidget {
  final VoidCallback _reloadScheduleScreen;
  final ScheduleColumnConfig columnConfig;
  final TimeOfDay rowByTime;
  final String lessonType;
  final List<LessonResponseDto> lessons;
  final List<PlanningLessonResponseDto> planLessons;
  final List<ConflictResponseDto> conflicts;

  const ScheduleCellWidget({
    super.key,
    required this.columnConfig,
    required this.rowByTime,
    required this.lessonType,
    required this.lessons,
    required this.planLessons,
    required this.conflicts,
    required VoidCallback reloadScheduleScreen,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  @override
  Widget build(BuildContext context) {
    if (lessons.isEmpty && planLessons.isEmpty && conflicts.isEmpty) {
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
              for (int i = 0; i < conflicts.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                AlarmIconWidget(
                  onPressed: () {
                    log(
                      "Конфлікт - ${conflicts[i].lessonType}, ${conflicts[i].factId} конфліктує з планом ${conflicts[i].planId}",
                    );
                  },
                ),
              ],
              for (int i = 0; i < lessons.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                LessonCardWidget(lesson: lessons[i], allLessons: lessons, reloadScheduleScreen: _reloadScheduleScreen,),
              ],
              for (int i = 0; i < planLessons.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                PlanLessonCardWidget(planLesson: planLessons[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onCellTap() {
    log("Клікнули на дату: ${columnConfig.date}, час: $rowByTime, викладач: ${columnConfig.employeeName}, $lessonType");
  }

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
              Text('Створити урок', style: TextStyle(color: contentColor)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'paste',
          child: Row(
            children: [
              Icon(Icons.paste, size: 20, color: contentColor),
              const SizedBox(width: 8),
              Text('Вставити урок', style: TextStyle(color: contentColor)),
            ],
          ),
        ),
      ],
    );

    switch (selectedValue) {
      case 'create':
        log("Створити урок через меню: дата ${columnConfig.date}, час $rowByTime, викладач ID ${columnConfig.employeeId}");
        break;
      case 'paste':
        log("Меню: Вставити урок на ${columnConfig.date}, $rowByTime, викладач ID: ${columnConfig.employeeId}");
        break;
    }
  }
}
