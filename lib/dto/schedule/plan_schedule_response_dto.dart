import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';

class PlanScheduleDto {
  OrganizationWithAllDetailsResponseDto organization;
  List<EmployeeNameResponseDto> employeesData;
  List<PlanningLessonResponseDto> schedule;

  //<editor-fold desc="Data Methods">
  PlanScheduleDto({required this.organization, required this.employeesData, required this.schedule});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanScheduleDto &&
          runtimeType == other.runtimeType &&
          organization == other.organization &&
          employeesData == other.employeesData &&
          schedule == other.schedule);

  @override
  int get hashCode => organization.hashCode ^ employeesData.hashCode ^ schedule.hashCode;

  @override
  String toString() {
    return 'PlanScheduleDto{' +
        ' organization: $organization,' +
        ' employeesData: $employeesData,' +
        ' schedule: $schedule,' +
        '}';
  }

  PlanScheduleDto copyWith({
    OrganizationWithAllDetailsResponseDto? organization,
    List<EmployeeNameResponseDto>? employeesData,
    List<PlanningLessonResponseDto>? schedule,
  }) {
    return PlanScheduleDto(
      organization: organization ?? this.organization,
      employeesData: employeesData ?? this.employeesData,
      schedule: schedule ?? this.schedule,
    );
  }

  Map<String, dynamic> toMap() {
    return {'organization': this.organization, 'employeesData': this.employeesData, 'schedule': this.schedule};
  }

  factory PlanScheduleDto.fromMap(Map<String, dynamic> map) {
    return PlanScheduleDto(
      organization: OrganizationWithAllDetailsResponseDto.fromMap(map['organization'] as Map<String, dynamic>),
      employeesData: map['employeesData'] != null
          ? (map['employeesData'] as List).map((item) => EmployeeNameResponseDto.fromMap(item as Map<String, dynamic>)).toList()
          : [],
      schedule: map['schedule'] != null
          ? (map['schedule'] as List).map((item) => PlanningLessonResponseDto.fromMap(item as Map<String, dynamic>)).toList()
          : [],
    );
  }

  //</editor-fold>
}
