import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/plan_schedule_screens/plan_lesson_widgets/plan_lesson_widget.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/lessons_widgets/lesson_widget.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';

import '../../../../../../dto/lessons/lesson_response_dto.dart';
import '../../../../../../service/employee_service/data_provider.dart';

class PlanLessonCardWidget extends StatelessWidget {
  final VoidCallback _reloadScheduleScreen;
  final PlanningLessonResponseDto planningLesson;

  const PlanLessonCardWidget({
    super.key,
    required this.planningLesson,
    required VoidCallback reloadScheduleScreen,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dataProvider = context.read<DataProvider>();
    final lessonStatusData = FieldMetadata.getLessonStatusConfig(planningLesson.lessonStatus);

    return Container(
      decoration: BoxDecoration(
        color: lessonStatusData.color,
        borderRadius: BorderRadius.circular(VigVamConstants.myBorderRadiusDouble),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(7, 0, 0, 0),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(VigVamConstants.myBorderRadiusDouble - 5),
          border: Border.all(color: Colors.black, width: 0.3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    planningLesson.lessonTime != null
                        ? planningLesson.lessonTime!.format(context)
                        : '',
                    style: theme.textTheme.labelSmall,
                  ),                  const Spacer(),
                  Builder(
                    builder: (btnContext) {
                      return InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: () => _openMenuAtContext(btnContext, isStatusMenu: false, lesson: planningLesson),
                        onLongPress: () => _openMenuAtContext(btnContext, isStatusMenu: true, lesson: planningLesson),
                        child: const Padding(padding: EdgeInsets.all(4.0), child: Icon(Icons.menu, size: 12)),
                      );
                    },
                  ),
                ],
              ),
              if (planningLesson.childId != null) ...[
                Text(dataProvider.getChildName(planningLesson.childId!), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(planningLesson.comments, style: theme.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ] else ...[
                Text(planningLesson.comments, style: theme.textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _selectedMenuLesson(TapDownDetails details, BuildContext context, LessonResponseDto? lesson, PlanningLessonResponseDto planLesson) async {
    final position = details.globalPosition;
    final OverlayState? overlayState = Overlay.maybeOf(context);
    if (overlayState == null) return;
    final RenderBox overlay = overlayState.context.findRenderObject() as RenderBox;

    final theme = Theme.of(context);
    final menuBackgroundColor = theme.brightness == Brightness.dark ? theme.cardColor : Colors.black;

    final selectedValue = await showMenu<String>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      elevation: 6.0,
      color: menuBackgroundColor,
      position: RelativeRect.fromRect(Rect.fromPoints(position, position), Offset.zero & overlay.size),
      items: const [
        PopupMenuItem(
          value: 'info',
          height: 40,
          child: Center(child: Icon(Icons.info_outline, size: 20, color: Colors.white)),
        ),
        PopupMenuItem(
          value: 'phone',
          height: 40,
          child: Center(child: Icon(Icons.phone, size: 20, color: Colors.white)),
        ),
        PopupMenuItem(
          value: 'copy',
          height: 40,
          child: Center(child: Icon(Icons.copy, size: 20, color: Colors.white)),
        ),
      ],
    );

    switch (selectedValue) {
      case 'info':
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => PlanLessonWidget(lesson: planLesson,),
          ).then((isSaved) async {
            if (isSaved == true) {
              _reloadScheduleScreen();
            } else {
              log("Зміни скасовано");
            }
          });
        }
        break;
      case 'phone':
        await _callLessonContact(context, planLesson);
        break;
      case 'copy':
        context.read<DataProvider>().copyPlanLesson = planLesson;
        // log("Копіювати урок ID: ${lesson.id}");
        break;
    }
  }

  Future<void> _callLessonContact(BuildContext context, PlanningLessonResponseDto lesson) async {
    final String? rawPhone = await LessonsService().getLessonPhone(context, lesson.childId);

    if (rawPhone == null || rawPhone.trim().isEmpty) {
      if (context.mounted) VigVamDialogs.showCustomSnackBar(context, "Номер телефону не вказано", isError: true);
      return;
    }

    final String cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri telUri = Uri(scheme: 'tel', path: cleanPhone);

    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else if (context.mounted) {
      await Clipboard.setData(ClipboardData(text: rawPhone));
      VigVamDialogs.showCustomSnackBar(context, "Не вдалося зробити виклик $rawPhone\nСкопійовано в буфер", isError: true);
    }
  }

  Future<void> _openMenuAtContext(BuildContext context, {required bool isStatusMenu, required PlanningLessonResponseDto lesson}) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final RenderBox? overlay = Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;

    if (box == null || overlay == null || !box.hasSize) return;

    final Offset topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
    final Offset bottomRight = box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay);

    final RelativeRect position = RelativeRect.fromRect(Rect.fromPoints(topLeft, bottomRight), Offset.zero & overlay.size);

    final theme = Theme.of(context);
    final menuBackgroundColor = theme.brightness == Brightness.dark ? theme.cardColor : Colors.black;

    if (!isStatusMenu) {
      final selectedValue = await showMenu<String>(
        context: context,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        elevation: 6.0,
        color: menuBackgroundColor,
        position: position,
        items: const [
          PopupMenuItem(
            value: 'info',
            height: 40,
            child: Center(child: Icon(Icons.info_outline, size: 20, color: Colors.white)),
          ),
          PopupMenuItem(
            value: 'phone',
            height: 40,
            child: Center(child: Icon(Icons.phone, size: 20, color: Colors.white)),
          ),
          PopupMenuItem(
            value: 'copy',
            height: 40,
            child: Center(child: Icon(Icons.copy, size: 20, color: Colors.white)),
          ),
        ],
      );

      if (!context.mounted) return;
      switch (selectedValue) {
        case 'info':
          showDialog(
            context: context,
            builder: (context) => PlanLessonWidget(lesson: lesson),
          ).then((isSaved) {
            if (isSaved == true) _reloadScheduleScreen();
          });
          break;
        case 'phone':
          await _callLessonContact(context, lesson);
          log("подзвонити урок ID: ${lesson.id}");
          break;
        case 'copy':
          context.read<DataProvider>().copyPlanLesson = lesson;
          break;
      }
    } else {
      final selectedStatus = await showMenu<String>(
        context: context,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        elevation: 6.0,
        color: menuBackgroundColor,
        position: position,
        items: [_buildStatusMenuItem('CANCELED')],
      );

      if (selectedStatus != null && context.mounted) {
        lesson.lessonStatus = selectedStatus;
        bool success = await LessonsService().updatePlanLesson(lesson, context);
        if (success && context.mounted) VigVamDialogs.showCustomSnackBar(context, "Статус змінено успішно");
        _reloadScheduleScreen();
      }
    }
  }

  PopupMenuItem<String> _buildStatusMenuItem(String statusKey) {
    final cfg = FieldMetadata.lessonStatusConfig[statusKey];
    return PopupMenuItem<String>(
      value: statusKey,
      height: 36,
      child: Text(
        cfg?.translation ?? statusKey,
        style: TextStyle(color: cfg?.color ?? Colors.white, fontWeight: FontWeight.normal),
      ),
    );
  }
}
