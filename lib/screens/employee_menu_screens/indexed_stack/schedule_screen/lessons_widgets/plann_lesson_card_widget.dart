import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';


class PlanLessonCardWidget extends StatelessWidget {
  final PlanningLessonResponseDto planLesson;

  const PlanLessonCardWidget({super.key, required this.planLesson});

  @override
  Widget build(BuildContext context) {
    final DataProvider dataProvider = context.read<DataProvider>();
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(VigVamConstants.myBorderRadiusDouble),
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 0.3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dataProvider.getChildName(planLesson.childId),
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 9, color: theme.textTheme.bodySmall?.color?.withOpacity(0.7)),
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
    );
  }
}