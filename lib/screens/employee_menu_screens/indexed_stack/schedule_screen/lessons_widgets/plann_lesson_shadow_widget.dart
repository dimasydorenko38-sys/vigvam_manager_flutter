import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';

class PlanLessonShadowWidget extends StatelessWidget {
  final PlanningLessonResponseDto planLesson;
  final ScheduleColumnConfig columnConfig;
  final VoidCallback _reloadScheduleScreen;


  const PlanLessonShadowWidget({super.key, required this.planLesson, required this.columnConfig, required VoidCallback reloadScheduleScreen,
  }) : _reloadScheduleScreen = reloadScheduleScreen;

  @override
  Widget build(BuildContext context) {
    final DataProvider dataProvider = context.read<DataProvider>();
    final theme = Theme.of(context);
    final lessonsService = LessonsService();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(VigVamConstants.myBorderRadiusDouble),
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 0.3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          spacing: 4,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dataProvider.getChildName(planLesson.childId),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 9,
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (planLesson.comments.isNotEmpty)
                    Text(
                      planLesson.comments,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 8, fontStyle: FontStyle.italic, color: Colors.grey[500]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            InkWell(
              child: Icon(Icons.add, size: 16, color: Colors.black12,),
              onLongPress: () async {
                // 1. Показуємо діалог підтвердження
                final bool? confirmed = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text("Створити урок з плану?"),
                      // content: const Text(""),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false), // Скасувати
                          child: const Text("Ні"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true), // Підтвердити
                          child: const Text("Так"),
                        ),
                      ],
                    );
                  },
                );

                // 2. Якщо користувач натиснув "Так" (confirmed == true)
                if (confirmed == true) {
                  if (!context.mounted) return;

                  // 3. Виконуємо запит до сервісу
                  final success = await lessonsService.createLessonByPlanLesson(
                    context,
                    planLesson.id,
                    columnConfig.date,
                  );

                  // 4. Якщо все успішно — оновлюємо екран
                  if (success && context.mounted) {
                    VigVamDialogs.showCustomSnackBar(context, "Урок створено з плану");
                    _reloadScheduleScreen();
                    // Тут за бажанням можна показати снекбар про успіх
                  }
                  if(!success && context.mounted){
                    VigVamDialogs.showCustomSnackBar(context, "Помилка створення уроку", isError: true);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
