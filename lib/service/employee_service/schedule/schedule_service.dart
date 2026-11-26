import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/dto/lessons/lesson_response_dto.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/conflict_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/plan_schedule_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/schedule_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/indexed_stack/schedule_screen/schedule_screen.dart';
import 'package:vigvam_manager/service/api/api_service.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';

class ScheduleService {
  static final Dio _dio = ApiService().dio;

  static Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>>> buildGroupedLessons(
    ScheduleResponseDto scheduleDto,
  ) {
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>>> groupedMap = {};

    const TimeOfDay overflowTime = TimeOfDay(hour: 00, minute: 0);
    final settingsList = scheduleDto.organization.settingLessonsTimesList;
    final defaultSetting = settingsList.isNotEmpty ? settingsList.values.first : null;

    // 1. Проходимо по кожному дню в розкладі
    scheduleDto.schedule.forEach((date, daySchedule) {
      // Збираємо унікальні типи уроків, які є в цьому дні (або беремо з налаштувань)
      final allLessonTypes = {...settingsList.keys, ...daySchedule.lessons.map((l) => l.lessonType)};

      for (var lessonType in allLessonTypes) {
        final setting = settingsList[lessonType] ?? defaultSetting;
        final workTimes = setting != null ? ScheduleService.generateWorkTimes(setting) : <TimeOfDay>[];

        // Ініціалізація структури для тижня/дня/типу
        groupedMap.putIfAbsent(lessonType, () => {});
        groupedMap[lessonType]!.putIfAbsent(date, () => {});

        for (var empId in daySchedule.employeeIds) {
          groupedMap[lessonType]![date]!.putIfAbsent(empId, () => {});

          // Створюємо колонку-конфіг для твого методу findLessons
          final columnConfig = ScheduleColumnConfig(day: null, date: date, employeeId: empId, employeeName: '');

          // Фільтруємо уроки цього викладача І конкретного типу одразу на старті
          final employeeLessonsOfType = daySchedule.lessons
              .where((l) => l.employeeId == empId && l.lessonType == lessonType)
              .toList();

          List<LessonResponseDto> matchedLessonsForEmployee = [];

          // 2. Розкладаємо по стандартних робочих годинах за допомогою твого методу
          for (var time in workTimes) {
            // Передаємо вже відфільтровані за типом і викладачем уроки у findLessons
            final lessonsInSlot = _findLessons(employeeLessonsOfType, columnConfig, time, setting);

            groupedMap[lessonType]![date]![empId]![time] = lessonsInSlot;
            matchedLessonsForEmployee.addAll(lessonsInSlot);
          }

          // 3. Шукаємо оверфлоу (уроки цього викладача й типу, які не потрапили в жоден слот)
          final overflowLessons = employeeLessonsOfType.where((lesson) => !matchedLessonsForEmployee.contains(lesson)).toList();

          if (overflowLessons.isNotEmpty) {
            groupedMap[lessonType]![date]![empId]![overflowTime] = overflowLessons;
          }
        }
      }
    });

    return groupedMap;
  }

  static List<LessonResponseDto> _findLessons(
    List<LessonResponseDto> lessons,
    ScheduleColumnConfig columnConfig,
    TimeOfDay rowByTime,
    SettingLessonsTimeResponseDto? settingOrg,
  ) {
    if (settingOrg == null) return [];
    int slotStartMinutes = rowByTime.hour * 60 + rowByTime.minute;
    int slotEndMinutes = slotStartMinutes + settingOrg.lessonDurationMinutes;
    return lessons.where((lesson) {
      if (lesson.employeeId != columnConfig.employeeId) {
        return false;
      }
      int lessonStartMinutes = lesson.lessonDateTime.hour * 60 + lesson.lessonDateTime.minute;
      return lessonStartMinutes >= slotStartMinutes && lessonStartMinutes < slotEndMinutes;
    }).toList();
  }

  static Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>>> buildGroupedPlanningLessons(
    ScheduleResponseDto scheduleDto,
  ) {
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>>> groupedMap = {};
    const TimeOfDay overflowTime = TimeOfDay(hour: 00, minute: 0);
    final settingsList = scheduleDto.organization.settingLessonsTimesList;
    final defaultSetting = settingsList.isNotEmpty ? settingsList.values.first : null;

    scheduleDto.schedule.forEach((date, daySchedule) {
      // Збираємо всі можливі типи уроків (і з налаштувань, і з даних дня)
      final allLessonTypes = {...settingsList.keys, ...daySchedule.planningLessons.map((p) => p.lessonType)};

      for (var lessonType in allLessonTypes) {
        final setting = settingsList[lessonType] ?? defaultSetting;
        final workTimes = setting != null ? ScheduleService.generateWorkTimes(setting) : <TimeOfDay>[];

        groupedMap.putIfAbsent(lessonType, () => {});
        groupedMap[lessonType]!.putIfAbsent(date, () => {});

        for (var empId in daySchedule.employeeIds) {
          groupedMap[lessonType]![date]!.putIfAbsent(empId, () => {});

          // Фільтруємо плани цього працівника та цього типу уроку
          final employeePlansOfType = daySchedule.planningLessons
              .where((p) => p.employeeId == empId && p.lessonType == lessonType)
              .toList();

          List<PlanningLessonResponseDto> matchedPlansForEmployee = [];

          // Розкладаємо по слотах робочого часу
          for (var time in workTimes) {
            final plansInSlot = employeePlansOfType.where((p) => p.lessonTime == time).toList();
            groupedMap[lessonType]![date]![empId]![time] = plansInSlot;
            matchedPlansForEmployee.addAll(plansInSlot);
          }

          // Все, що не потрапило у стандартні робочі слоти, летить в оверфлоу
          final overflowPlans = employeePlansOfType.where((p) => !matchedPlansForEmployee.contains(p)).toList();

          if (overflowPlans.isNotEmpty) {
            groupedMap[lessonType]![date]![empId]![overflowTime] = overflowPlans;
          }
        }
      }
    });

    return groupedMap;
  }

  static Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>>> buildGroupedConflicts(
    ScheduleResponseDto scheduleDto,
  ) {
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>>> groupedMap = {};
    const TimeOfDay overflowTime = TimeOfDay(hour: 00, minute: 0);
    final settingsList = scheduleDto.organization.settingLessonsTimesList;
    final defaultSetting = settingsList.isNotEmpty ? settingsList.values.first : null;

    scheduleDto.schedule.forEach((date, daySchedule) {
      // Збираємо всі можливі типи уроків
      final allLessonTypes = {...settingsList.keys, ...daySchedule.conflictList.map((c) => c.lessonType)};

      for (var lessonType in allLessonTypes) {
        final setting = settingsList[lessonType] ?? defaultSetting;
        final workTimes = setting != null ? ScheduleService.generateWorkTimes(setting) : <TimeOfDay>[];

        groupedMap.putIfAbsent(lessonType, () => {});
        groupedMap[lessonType]!.putIfAbsent(date, () => {});

        for (var empId in daySchedule.employeeIds) {
          groupedMap[lessonType]![date]!.putIfAbsent(empId, () => {});

          // Фільтруємо конфлікти цього працівника та типу уроку для цього дня
          final employeeConflictsOfType = daySchedule.conflictList
              .where((c) => c.employeeId == empId && c.lessonType == lessonType)
              .toList();

          List<ConflictResponseDto> matchedConflictsForEmployee = [];

          // Розкладаємо по слотах робочого часу за годинами/хвилинами startTime
          for (var time in workTimes) {
            final conflictsInSlot = employeeConflictsOfType.where((c) {
              return c.startTime.hour == time.hour && c.startTime.minute == time.minute;
            }).toList();

            groupedMap[lessonType]![date]![empId]![time] = conflictsInSlot;
            matchedConflictsForEmployee.addAll(conflictsInSlot);
          }

          // Все, що не влізло у стандартні робочі години — в оверфлоу
          final overflowConflicts = employeeConflictsOfType.where((c) => !matchedConflictsForEmployee.contains(c)).toList();

          if (overflowConflicts.isNotEmpty) {
            groupedMap[lessonType]![date]![empId]![overflowTime] = overflowConflicts;
          }
        }
      }
    });

    return groupedMap;
  }

  static List<TimeOfDay> generateWorkTimes(SettingLessonsTimeResponseDto? settingLessonsTimeResponseDto) {
    if (settingLessonsTimeResponseDto == null) return [];
    List<TimeOfDay> workTimes = [];
    int currentMinutes =
        settingLessonsTimeResponseDto.firstHourOfWork.hour * 60 + settingLessonsTimeResponseDto.firstHourOfWork.minute;
    int endMinutes = settingLessonsTimeResponseDto.lastHourOfWork.hour * 60 + settingLessonsTimeResponseDto.lastHourOfWork.minute;

    int stepMinutes = settingLessonsTimeResponseDto.lessonDurationMinutes + settingLessonsTimeResponseDto.breakDurationMinutes;

    while (currentMinutes + settingLessonsTimeResponseDto.lessonDurationMinutes <= endMinutes) {
      int hour = currentMinutes ~/ 60;
      int minute = currentMinutes % 60;

      workTimes.add(TimeOfDay(hour: hour, minute: minute));

      currentMinutes += stepMinutes;
    }

    workTimes.add((TimeOfDay(hour: 00, minute:  00)));
    return workTimes;
  }

  // Для фактів (уроків)
  static Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>> getLessonsExcludingType(
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>>> fullMap,
    List<String> excludedTypes,
  ) {
    Map<DateTime, Map<int, Map<TimeOfDay, List<LessonResponseDto>>>> remainingMap = {};
    fullMap.forEach((lessonType, dateMap) {
      if (!excludedTypes.contains(lessonType)) {
        dateMap.forEach((date, empMap) {
          remainingMap.putIfAbsent(date, () => {});
          empMap.forEach((empId, timeMap) {
            remainingMap[date]!.putIfAbsent(empId, () => {});
            timeMap.forEach((time, list) {
              remainingMap[date]![empId]!.putIfAbsent(time, () => []);
              remainingMap[date]![empId]![time]!.addAll(list);
            });
          });
        });
      }
    });
    return remainingMap;
  }

  // Для планів
  static Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>> getPlanLessonExcludingType(
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>>> fullMap,
    List<String> excludedTypes,
  ) {
    Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>> remainingMap = {};
    fullMap.forEach((lessonType, dateMap) {
      if (!excludedTypes.contains(lessonType)) {
        dateMap.forEach((date, empMap) {
          remainingMap.putIfAbsent(date, () => {});
          empMap.forEach((empId, timeMap) {
            remainingMap[date]!.putIfAbsent(empId, () => {});
            timeMap.forEach((time, list) {
              remainingMap[date]![empId]!.putIfAbsent(time, () => []);
              remainingMap[date]![empId]![time]!.addAll(list);
            });
          });
        });
      }
    });
    return remainingMap;
  }

  // Для конфліктів
  static Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>> getConflictExcludingType(
    Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>>> fullMap,
    List<String> excludedTypes,
  ) {
    Map<DateTime, Map<int, Map<TimeOfDay, List<ConflictResponseDto>>>> remainingMap = {};
    fullMap.forEach((lessonType, dateMap) {
      if (!excludedTypes.contains(lessonType)) {
        dateMap.forEach((date, empMap) {
          remainingMap.putIfAbsent(date, () => {});
          empMap.forEach((empId, timeMap) {
            remainingMap[date]!.putIfAbsent(empId, () => {});
            timeMap.forEach((time, list) {
              remainingMap[date]![empId]!.putIfAbsent(time, () => []);
              remainingMap[date]![empId]![time]!.addAll(list);
            });
          });
        });
      }
    });
    return remainingMap;
  }

  static List<PlanningLessonResponseDto> excludeAndMergePlanLessonTypes(
    List<PlanningLessonResponseDto>? originalLessons,
    List<String> typesToExclude, // Типи уроків, які треба ПРИБРАТИ
  ) {
    if (originalLessons == null || originalLessons.isEmpty) return [];

    return originalLessons.where((lesson) {
      final lessonType = lesson.lessonType;
      if (lessonType == null) return true; // або false, залежно від бізнес-логіки

      return !typesToExclude.contains(lessonType);
    }).toList();
  }

  static Future<ScheduleResponseDto?> loadScheduleResponseDto(
    DataProvider dataProvider,
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (dataProvider.accessProvider.isDevProcess) return MockData().schedule;
    try {
      Map<String, dynamic> dataRequest = {
        "organizationId": dataProvider.accessProvider.selectedOrgId,
        "startDate": startDate.toIso8601String(),
        "endDate": endDate.toIso8601String(),
      };
      final response = await _dio.get("/api/schedule/period", data: dataRequest);
      return ScheduleResponseDto.fromMap(response.data);
    } catch (e) {
      log("Помилка завантаження розкладу (${startDate.toString()} - ${endDate.toString()}): $e");
      return null;
    }
  }

  static Future<PlanScheduleDto?> loadPlanScheduleResponseDto(DataProvider dataProvider) async {
    if (dataProvider.accessProvider.isDevProcess) return MockData().planSchedule;
    dataProvider.isLoading = true;
    try {
      Map<String, dynamic> dataRequest = {"organizationId": dataProvider.accessProvider.selectedOrgId};
      final response = await _dio.get("/api/planning_lesson/getPlanSchedule", data: dataRequest);
      dataProvider.isLoading = false;
      return PlanScheduleDto.fromMap(response.data);
    } catch (e) {
      log("Помилка завантаження планового розкладу : $e");
      dataProvider.isLoading = false;
      return null;
    }
  }

  static bool findPlanLessonByTime(SettingLessonsTimeResponseDto settingOrg, TimeOfDay time, PlanningLessonResponseDto lesson) {
    if (lesson.lessonTime == null) return false;
    int slotStartMinutes = time.hour * 60 + time.minute;
    int slotEndMinutes = slotStartMinutes + settingOrg.lessonDurationMinutes;
    int lessonStartMinutes = lesson.lessonTime!.hour * 60 + lesson.lessonTime!.minute;
    return lessonStartMinutes >= slotStartMinutes && lessonStartMinutes < slotEndMinutes;
  }
}
