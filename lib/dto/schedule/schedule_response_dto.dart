import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/schedule/day_schedule_response_dto.dart';
import 'package:vigvam_manager/dto/user/employee_name_response_dto.dart';

class ScheduleResponseDto {
  OrganizationWithAllDetailsResponseDto organization;
  List<EmployeeNameResponseDto> employeesData;
  Map<DateTime, DayScheduleResponseDto> schedule;

  //<editor-fold desc="Data Methods">
  ScheduleResponseDto({required this.organization, required this.employeesData, required this.schedule});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleResponseDto &&
          runtimeType == other.runtimeType &&
          organization == other.organization &&
          employeesData == other.employeesData &&
          schedule == other.schedule);

  @override
  int get hashCode => organization.hashCode ^ employeesData.hashCode ^ schedule.hashCode;

  @override
  String toString() {
    return 'ScheduleResponseDto{' +
        ' organization: $organization,' +
        ' employeesData: $employeesData,' +
        ' schedule: $schedule,' +
        '}';
  }

  ScheduleResponseDto copyWith({
    OrganizationWithAllDetailsResponseDto? organization,
    List<EmployeeNameResponseDto>? employeesData,
    Map<DateTime, DayScheduleResponseDto>? schedule,
  }) {
    return ScheduleResponseDto(
      organization: organization ?? this.organization,
      employeesData: employeesData ?? this.employeesData,
      schedule: schedule ?? this.schedule,
    );
  }

  Map<String, dynamic> toMap() {
    return {'organization': this.organization, 'employeesData': this.employeesData, 'schedule': this.schedule};
  }

  factory ScheduleResponseDto.fromMap(Map<String, dynamic> map) {
    return ScheduleResponseDto(
      organization: OrganizationWithAllDetailsResponseDto.fromMap(map['organization']),
      employeesData: (map['employeesData'] as List).map((em) => EmployeeNameResponseDto.fromMap(em)).toList(),
      schedule: (map['schedule'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(DateTime.parse(key), DayScheduleResponseDto.fromMap(value as Map<String, dynamic>)),
      ),
    );
  }

  //</editor-fold>
}
