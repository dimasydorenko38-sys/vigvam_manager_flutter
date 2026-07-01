import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/role_user_enum.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';
import 'package:vigvam_manager/dto/user/salary_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/employee/employee_api_service.dart';

class ContractEmployeeResponseDto {

  final EmployeeApiService _employeeApiService = EmployeeApiService();

  int id;
  int employee;
  int organization;
  int? masterEmployee;

  List<SalaryResponseDto> salary;
  RoleUser role;

  DateTime? disableDate;
  DateTime? activatedDate;
  DateTime? createdAt;
  int? createdBy;
  int? lastModifiedBy;
  DateTime? lastModifiedDate;

  Status status;

  CardDataModel toCardModel(BuildContext context) {
    List<SelectableGenericItem> dropdownRoles = RoleUser.values.map((r) => SelectableGenericItem.fromRoleUser(r)).toList();
    List<SelectableGenericItem> dropdownEmployee = context
        .read<DataProvider>()
        .allEmployeeNamesByOrgMap
        .values
        .expand((list) => list)
        .map((e) => SelectableGenericItem.fromEmployeeEntity(e))
        .toList();

    return CardDataModel(
      id: id,
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(key: "role", value: role, isDropdown: true, dropdownItems: dropdownRoles),
        if (masterEmployee != null)
          CardField(key: "masterEmployee", value: masterEmployee, isDropdown: true, dropdownItems: dropdownEmployee),
      ],
    );
  }

  CardDataModel toCardModelForInfo() {

    return CardDataModel(
      id: id,
      fields: [
        CardField(key: "activatedDate", value: activatedDate),
        CardField(key: "createdAt", value: createdAt),
        CardField(key: "createdBy", value: createdBy.toString()),
        CardField(key: "lastModifiedDate", value: lastModifiedDate),
        CardField(key: "lastModifiedBy", value: lastModifiedBy),
        CardField(key: "disableDate", value: disableDate),
      ],
    );
  }


  //<editor-fold desc="Data Methods">
  ContractEmployeeResponseDto({
    required this.id,
    required this.employee,
    required this.organization,
    required this.masterEmployee,
    required this.salary,
    required this.role,
    required this.disableDate,
    required this.activatedDate,
    required this.createdAt,
    required this.createdBy,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.status,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContractEmployeeResponseDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          employee == other.employee &&
          organization == other.organization &&
          masterEmployee == other.masterEmployee &&
          salary == other.salary &&
          role == other.role &&
          disableDate == other.disableDate &&
          activatedDate == other.activatedDate &&
          createdAt == other.createdAt &&
          createdBy == other.createdBy &&
          lastModifiedBy == other.lastModifiedBy &&
          lastModifiedDate == other.lastModifiedDate &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      employee.hashCode ^
      organization.hashCode ^
      masterEmployee.hashCode ^
      salary.hashCode ^
      role.hashCode ^
      disableDate.hashCode ^
      activatedDate.hashCode ^
      createdAt.hashCode ^
      createdBy.hashCode ^
      lastModifiedBy.hashCode ^
      lastModifiedDate.hashCode ^
      status.hashCode;

  @override
  String toString() {
    return 'ContractEmployeeResponseDto{' +
        ' id: $id,' +
        ' employee: $employee,' +
        ' organization: $organization,' +
        ' masterEmployee: $masterEmployee,' +
        ' salary: $salary,' +
        ' role: $role,' +
        ' disableDate: $disableDate,' +
        ' activatedDate: $activatedDate,' +
        ' createdAt: $createdAt,' +
        ' createdBy: $createdBy,' +
        ' lastModifiedBy: $lastModifiedBy,' +
        ' lastModifiedDate: $lastModifiedDate,' +
        ' status: $status,' +
        '}';
  }

  ContractEmployeeResponseDto copyWith({
    int? id,
    int? employee,
    int? organization,
    int? masterEmployee,
    List<SalaryResponseDto>? salary,
    RoleUser? role,
    DateTime? disableDate,
    DateTime? activatedDate,
    DateTime? createdAt,
    int? createdBy,
    int? lastModifiedBy,
    DateTime? lastModifiedDate,
    Status? status,
  }) {
    return ContractEmployeeResponseDto(
      id: id ?? this.id,
      employee: employee ?? this.employee,
      organization: organization ?? this.organization,
      masterEmployee: masterEmployee ?? this.masterEmployee,
      salary: salary ?? this.salary,
      role: role ?? this.role,
      disableDate: disableDate ?? this.disableDate,
      activatedDate: activatedDate ?? this.activatedDate,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      lastModifiedDate: lastModifiedDate ?? this.lastModifiedDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'employee': this.employee,
      'organization': this.organization,
      'masterEmployee': this.masterEmployee,
      'salary': this.salary,
      'role': this.role,
      'disableDate': this.disableDate,
      'activatedDate': this.activatedDate,
      'createdAt': this.createdAt,
      'createdBy': this.createdBy,
      'lastModifiedBy': this.lastModifiedBy,
      'lastModifiedDate': this.lastModifiedDate,
      'status': this.status,
    };
  }

  factory ContractEmployeeResponseDto.fromMap(Map<String, dynamic> map) {
    return ContractEmployeeResponseDto(
      id: map['id'] as int,
      employee: map['employee'] as int,
      organization: map['organization'] as int,
      // Дозволяємо null для masterEmployee
      masterEmployee: map['masterEmployee'] as int?,
      salary: (map['salary'] as List<dynamic>?)
          ?.map((item) => SalaryResponseDto.fromMap(item as Map<String, dynamic>))
          .toList() ?? [],
      role: RoleUser.values.byName(map['role'] as String),
      disableDate: map['disableDate'] != null ? DateTime.tryParse(map['disableDate']) : null,
      activatedDate: map['activatedDate'] != null ? DateTime.tryParse(map['activatedDate']) : null,
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      createdBy: map['createdBy'] as int?,
      lastModifiedBy: map['lastModifiedBy'] as int?,
      lastModifiedDate: map['lastModifiedDate'] != null ? DateTime.tryParse(map['lastModifiedDate']) : null,
      status: Status.values.byName(map['status'] as String),
    );
  }

  //</editor-fold>
}
