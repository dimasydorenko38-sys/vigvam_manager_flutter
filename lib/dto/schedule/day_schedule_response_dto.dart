import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';

class DayScheduleResponseDto {
  DateTime date;
  List<int> employeeIds;
  List<LessonResponseDto> lessons;
  List<PlanningLessonResponseDto> planningLessons;
  List<ConflictResponseDto> conflictList;

  //<editor-fold desc="Data Methods">
  DayScheduleResponseDto({
    required this.date,
    required this.employeeIds,
    required this.lessons,
    required this.planningLessons,
    required this.conflictList,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayScheduleResponseDto &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          employeeIds == other.employeeIds &&
          lessons == other.lessons &&
          planningLessons == other.planningLessons &&
          conflictList == other.conflictList);

  @override
  int get hashCode => date.hashCode ^ employeeIds.hashCode ^ lessons.hashCode ^ planningLessons.hashCode ^ conflictList.hashCode;

  @override
  String toString() {
    return 'DayScheduleResponseDto{' +
        ' date: $date,' +
        ' employeeIds: $employeeIds,' +
        ' lessons: $lessons,' +
        ' planningLessons: $planningLessons,' +
        ' conflictList: $conflictList,' +
        '}';
  }

  DayScheduleResponseDto copyWith({
    DateTime? date,
    List<int>? employeeIds,
    List<LessonResponseDto>? lessons,
    List<PlanningLessonResponseDto>? planningLessons,
    List<ConflictResponseDto>? conflictList,
  }) {
    return DayScheduleResponseDto(
      date: date ?? this.date,
      employeeIds: employeeIds ?? this.employeeIds,
      lessons: lessons ?? this.lessons,
      planningLessons: planningLessons ?? this.planningLessons,
      conflictList: conflictList ?? this.conflictList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': this.date,
      'employeeIds': this.employeeIds,
      'lessons': this.lessons,
      'planningLessons': this.planningLessons,
      'conflictList': this.conflictList,
    };
  }

  factory DayScheduleResponseDto.fromMap(Map<String, dynamic> map) {
    return DayScheduleResponseDto(
      date: DateTime.parse(map['date']),

      // Перетворюємо List<dynamic> на List<int>
      employeeIds: (map['employeeIds'] as List<dynamic>)
          .map((id) => (id as num).toInt())
          .toList(),

      // Мапимо сирі мапи у LessonResponseDto (з перевіркою на null, якщо раптом прийде null)
      lessons: (map['lessons'] as List<dynamic>? ?? [])
          .map((l) => LessonResponseDto.fromMap(l as Map<String, dynamic>))
          .toList(),

      // Мапимо planningLessons
      planningLessons: (map['planningLessons'] as List<dynamic>? ?? [])
          .map((p) => PlanningLessonResponseDto.fromMap(p as Map<String, dynamic>))
          .toList(),

      // Мапимо conflictList
      conflictList: (map['conflictList'] as List<dynamic>? ?? [])
          .map((c) => ConflictResponseDto.fromMap(c as Map<String, dynamic>))
          .toList(),
    );
  }

  //</editor-fold>
}
